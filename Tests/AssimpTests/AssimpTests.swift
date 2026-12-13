import Assimp
import Testing

@Test func testAssimpVersion() throws {
    let major = aiGetVersionMajor()
    let minor = aiGetVersionMinor()
    let revision = aiGetVersionRevision()
    #expect(major >= 5)
    #expect(minor >= 0)
    #expect(revision >= 0)
}

@Test func testAssimpExtensionList() throws {
    var extString = aiString()
    aiGetExtensionList(&extString)
    withUnsafePointer(to: extString.data) { ptr in
        let rawPtr = UnsafeRawPointer(ptr).assumingMemoryBound(to: UInt8.self)
        let buffer = UnsafeBufferPointer(start: rawPtr, count: Int(extString.length))
        if let decoded = String(validating: buffer, as: UTF8.self) {
            #expect(!decoded.isEmpty)
            #expect(decoded.contains(".obj") || decoded.contains(".gltf") || decoded.contains(".fbx"))
        }
    }
}

@Test func testAssimpLegalString() throws {
    if let rawLegal = aiGetLegalString() {
        let legalString = String(cString: rawLegal)
        #expect(!legalString.isEmpty)
    }
}
