// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Apple", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.602/CAssimp_Apple.artifactbundle.zip", checksum: "c9f75454b0bf26c7304b5e5ecc23e1f7b97428f2df6b198a9d5fe73db21267dc"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Linux", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.602/CAssimp_Linux.artifactbundle.zip", checksum: "66d259d912054b6b045640615874aa0595a5a14ce13b57d67dfc87f04ac41c58"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Windows", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.602/CAssimp_Windows.artifactbundle.zip", checksum: "dc1f348f94edcd3a165e0610efefef10dfce48fee734eb7b60578b21035b522e"),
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
    platforms: platforms,
    products: [.library(name: "Assimp", targets: ["Assimp"])],
    targets: binaries + [
        .target(name: "Assimp", dependencies: binaries.map { .target(name: $0.name) }, linkerSettings: systemLibraries),
        .testTarget(name: "AssimpTests", dependencies: ["Assimp"])
    ],
    cxxLanguageStandard: .cxx17
)
