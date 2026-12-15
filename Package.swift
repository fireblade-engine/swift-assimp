// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Apple", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.603/CAssimp_Apple.artifactbundle.zip", checksum: "3dd416810d983528b878a76810806f8adc41f2390dc4221c7de857d0f5595c8b"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Linux", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.603/CAssimp_Linux.artifactbundle.zip", checksum: "8b9db42cdf5cc10093c73b706e7bbb16b19b91cbe9a65720848547a3f9a58faa"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Windows", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.603/CAssimp_Windows.artifactbundle.zip", checksum: "64e1dab73a4db305230f870cdf5f6f14f57e1f1862581231339b0753508337e6"),
]
#else
let binaries: [Target] = []
#endif
// END BINARIES

// BEGIN PLATFORMS (written by the shared-actions manifest writer from its platforms.json; empty on main)
let platforms: [SupportedPlatform] = [.macOS("15.0"), .iOS("18.0"), .tvOS("26.0"), .visionOS("26.0")]
// END PLATFORMS

// Assimp is C++ and uses zlib: Apple and Linux link the system zlib, Windows' archive carries Assimp's copy.
let systemLibraries: [LinkerSetting] = [
    .linkedLibrary("z", .when(platforms: [.macOS, .iOS, .tvOS, .visionOS, .linux])),
    .linkedLibrary("c++", .when(platforms: [.macOS, .iOS, .tvOS, .visionOS])),
    .linkedLibrary("stdc++", .when(platforms: [.linux]))
]

let package = Package(
    name: "swift-assimp",
    platforms: platforms.isEmpty ? nil : platforms, // SwiftPM rejects an empty list
    products: [.library(name: "Assimp", targets: ["Assimp"])],
    targets: binaries + [
        .target(name: "Assimp", dependencies: binaries.map { .target(name: $0.name) }, linkerSettings: systemLibraries),
        .testTarget(name: "AssimpTests", dependencies: ["Assimp"])
    ],
    cxxLanguageStandard: .cxx17
)
