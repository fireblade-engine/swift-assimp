// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Apple", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.600/CAssimp_Apple.artifactbundle.zip", checksum: "244c6ac0931a1da99f79ea48d5852980b34589458802e09699b48f4c1aad0449"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Linux", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.600/CAssimp_Linux.artifactbundle.zip", checksum: "81c7162c191238200e81da319fe2c36febf325638d108a96dea7fb3450e64efc"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Windows", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.600/CAssimp_Windows.artifactbundle.zip", checksum: "fd53a7c9c76c47e0a92d8a0f2f22d0a42308826df8bc2dcad901c03163e87a51"),
]
#else
let binaries: [Target] = []
#endif
// END BINARIES

// Assimp is C++ and uses zlib: Apple and Linux link the system zlib, Windows' archive carries Assimp's copy.
let systemLibraries: [LinkerSetting] = [
    .linkedLibrary("z", .when(platforms: [.macOS, .iOS, .tvOS, .visionOS, .linux])),
    .linkedLibrary("c++", .when(platforms: [.macOS, .iOS, .tvOS, .visionOS])),
    .linkedLibrary("stdc++", .when(platforms: [.linux]))
]

let package = Package(
    name: "swift-assimp",
    platforms: [.macOS(.v15), .iOS(.v18), .tvOS(.v26), .visionOS(.v26)],
    products: [.library(name: "Assimp", targets: ["Assimp"])],
    targets: binaries + [
        .target(name: "Assimp", dependencies: binaries.map { .target(name: $0.name) }, linkerSettings: systemLibraries),
        .testTarget(name: "AssimpTests", dependencies: ["Assimp"])
    ],
    cxxLanguageStandard: .cxx17
)
