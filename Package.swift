// swift-tools-version: 6.2
import PackageDescription

// BEGIN BINARIES (written by the shared-actions manifest writer; empty on main, filled at release tags)
#if os(macOS)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Apple", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.605/CAssimp_Apple.artifactbundle.zip", checksum: "8353898eb9c69f37fd13a2e3a9ef1fe784e051d20678b51586c5a9ba003806aa"),
]
#elseif os(Linux)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Linux", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.605/CAssimp_Linux.artifactbundle.zip", checksum: "ca9b1a9b4cc28f1cb15f91803dc4d0bbbd5a8fac0bd0a3d2a5086eb518e6185e"),
]
#elseif os(Windows)
let binaries: [Target] = [
    .binaryTarget(name: "CAssimp_Windows", url: "https://github.com/fireblade-engine/swift-assimp/releases/download/6.0.605/CAssimp_Windows.artifactbundle.zip", checksum: "803061ca5a9ca075f9bff6ee9e0fa173a61df7f00b9097a085f8b5e4b067a66e"),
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
