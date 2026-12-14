// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Apple", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.601/CAssimp_Apple.artifactbundle.zip", checksum: "e14392541665b74636e43f4722ad9c7959483d3783359a67814b7f942aa92a5f"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Linux", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.601/CAssimp_Linux.artifactbundle.zip", checksum: "89883a7ebf1fde155f3dfe1c9badabac86446040d15e6fbb9f8cc80500585eb1"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Windows", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.601/CAssimp_Windows.artifactbundle.zip", checksum: "b5792d8905213722715649bf457bb4b141db4eeb48dd80d8394ad32383a628fc"),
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
