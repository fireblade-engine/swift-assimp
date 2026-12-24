import Assimp
import Testing

/// Imports a model whose files exist only in memory: Assimp gets all of them through the callbacks of `aiFileIO`.
@Test func importReadsFurtherFilesThroughCallbacks() throws {
    let files = MemoryFiles([
        "triangle.obj": "mtllib triangle.mtl\nv 0 0 0\nv 1 0 0\nv 0 1 0\nusemtl red\nf 1 2 3\n",
        "triangle.mtl": "newmtl red\nKd 1 0 0\nmap_Bump -bm 0.5 bumps.png\n"
    ])
    let scene = try #require(files.importModel("triangle.obj"), "\(String(cString: aiGetErrorString()))")
    defer { aiReleaseImport(scene) }

    #expect(files.opened == ["triangle.obj", "triangle.mtl"])
    #expect(files.openCount == 0, "Assimp closes every file it opens")
    let mesh = try #require(scene.pointee.mMeshes[0]).pointee
    #expect(mesh.mNumVertices == 3)

    // The value stands only in the material file.
    let material = try #require(scene.pointee.mMaterials[Int(mesh.mMaterialIndex)])
    var strength: ai_real = 0
    #expect(aiGetMaterialFloatArray(material, _AI_MATKEY_OBJ_BUMPMULT_BASE, UInt32(aiTextureType_HEIGHT.rawValue), 0, &strength, nil) == aiReturn_SUCCESS)
    #expect(strength == 0.5)
}

@Test func importReportsAMissingFile() {
    let files = MemoryFiles([:])
    #expect(files.importModel("missing.obj") == nil)
    #expect(files.opened.isEmpty)
}

@Test func metadataAndMaterialNamesMatchTheImporter() throws {
    let model = """
    { "asset": { "version": "2.0", "generator": "swift-assimp" },
      "scene": 0, "scenes": [{ "nodes": [0] }], "nodes": [{ "mesh": 0 }],
      "meshes": [{ "primitives": [{ "attributes": { "POSITION": 0 }, "material": 0 }] }],
      "accessors": [{ "bufferView": 0, "componentType": 5126, "count": 3, "type": "VEC3" }],
      "bufferViews": [{ "buffer": 0, "byteLength": 36 }],
      "buffers": [{ "byteLength": 36, "uri": "data:application/octet-stream;base64,AAAAAAAAAAAAAAAAAACAPwAAAAAAAAAAAAAAAAAAgD8AAAAA" }],
      "images": [{ "uri": "bumps.png" }], "textures": [{ "source": 0 }],
      "materials": [{ "normalTexture": { "index": 0, "scale": 0.5 } }] }
    """
    let scene = try #require(aiImportFileFromMemory(model, UInt32(model.utf8.count), 0, "gltf"), "\(String(cString: aiGetErrorString()))")
    defer { aiReleaseImport(scene) }

    let metadata = try #require(scene.pointee.mMetaData).pointee
    let names = (0 ..< Int(metadata.mNumProperties)).map { text(metadata.mKeys[$0]) }
    #expect(names.contains(AI_METADATA_SOURCE_FORMAT))
    #expect(names.contains(AI_METADATA_SOURCE_GENERATOR))

    let material = try #require(scene.pointee.mMaterials[0])
    var scale: ai_real = 0
    #expect(aiGetMaterialFloatArray(material, _AI_MATKEY_GLTF_SCALE_BASE, UInt32(aiTextureType_NORMALS.rawValue), 0, &scale, nil) == aiReturn_SUCCESS)
    #expect(scale == 0.5)

    #expect(AI_METADATA_COLLADA_ID == "Collada_id")
}

private func text(_ string: aiString) -> String {
    withUnsafeBytes(of: string.data) { String(decoding: $0.prefix(Int(string.length)), as: UTF8.self) }
}

/// Files in memory, served to Assimp through the C callbacks.
private final class MemoryFiles {
    /// An open file: the position Assimp reads from next.
    final class Reader {
        let bytes: [UInt8]
        var position = 0
        init(_ bytes: [UInt8]) { self.bytes = bytes }
    }

    let contents: [String: [UInt8]]
    /// The names of the files Assimp opened.
    private(set) var opened: Set<String> = []
    private(set) var openCount = 0

    init(_ contents: [String: String]) { self.contents = contents.mapValues { Array($0.utf8) } }

    func importModel(_ name: String) -> UnsafePointer<aiScene>? {
        withExtendedLifetime(self) {
            var fileIO = aiFileIO(
                OpenProc: { fileIO, path, _ in
                    guard let fileIO, let path else { return nil }
                    return MemoryFiles.from(fileIO.pointee.UserData).open(String(cString: path))
                },
                CloseProc: { fileIO, file in
                    guard let fileIO, let file else { return }
                    MemoryFiles.from(fileIO.pointee.UserData).close(file)
                },
                UserData: Unmanaged.passUnretained(self).toOpaque().assumingMemoryBound(to: CChar.self)
            )
            return aiImportFileEx(name, 0, &fileIO)
        }
    }

    private func open(_ path: String) -> UnsafeMutablePointer<aiFile>? {
        // Assimp may put the model's folder in front, with the separator of the platform.
        let name = path.split(whereSeparator: { $0 == "/" || $0 == "\\" }).last.map(String.init) ?? path
        guard let bytes = contents[name] else { return nil }
        opened.insert(name)
        openCount += 1
        let file = UnsafeMutablePointer<aiFile>.allocate(capacity: 1)
        file.initialize(to: aiFile(
            ReadProc: { file, buffer, size, count in
                guard let file, let buffer, size > 0 else { return 0 }
                let reader = MemoryFiles.reader(file)
                let items = min(count, (reader.bytes.count - reader.position) / size)
                let range = reader.position ..< reader.position + items * size
                UnsafeMutableRawBufferPointer(start: buffer, count: range.count).copyBytes(from: reader.bytes[range])
                reader.position = range.upperBound
                return items
            },
            WriteProc: { _, _, _, _ in 0 },
            TellProc: { file in file.map { MemoryFiles.reader($0).position } ?? 0 },
            FileSizeProc: { file in file.map { MemoryFiles.reader($0).bytes.count } ?? 0 },
            SeekProc: { file, offset, origin in
                guard let file else { return aiReturn_FAILURE }
                let reader = MemoryFiles.reader(file)
                let start = switch origin {
                case aiOrigin_CUR: reader.position
                case aiOrigin_END: reader.bytes.count
                default: 0
                }
                guard start + offset <= reader.bytes.count else { return aiReturn_FAILURE }
                reader.position = start + offset
                return aiReturn_SUCCESS
            },
            FlushProc: { _ in },
            UserData: Unmanaged.passRetained(Reader(bytes)).toOpaque().assumingMemoryBound(to: CChar.self)
        ))
        return file
    }

    private func close(_ file: UnsafeMutablePointer<aiFile>) {
        Unmanaged<Reader>.fromOpaque(file.pointee.UserData).release()
        file.deinitialize(count: 1).deallocate()
        openCount -= 1
    }

    private static func from(_ userData: aiUserData) -> MemoryFiles { Unmanaged.fromOpaque(userData).takeUnretainedValue() }
    private static func reader(_ file: UnsafeMutablePointer<aiFile>) -> Reader { Unmanaged.fromOpaque(file.pointee.UserData).takeUnretainedValue() }
}
