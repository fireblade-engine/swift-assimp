# swift-assimp

[![license](https://img.shields.io/badge/license-MIT-brightgreen.svg)](LICENSE)
[![release](https://img.shields.io/github/v/release/fireblade-engine/swift-assimp)](https://github.com/fireblade-engine/swift-assimp/releases/latest)
[![build](https://github.com/fireblade-engine/swift-assimp/actions/workflows/dependency.yml/badge.svg?branch=main)](https://github.com/fireblade-engine/swift-assimp/actions/workflows/dependency.yml)

[Assimp](https://github.com/assimp/assimp), the Open Asset Import Library for 3D model formats, as a Swift package with prebuilt static libraries. Developed and maintained as part of the [Fireblade Game Engine project](https://github.com/fireblade-engine).

---

## Installation

swift-assimp requires Swift 6.2 or later and Swift Package Manager (SPM). It supports macOS, iOS, tvOS, and visionOS (arm64), Linux (x86_64), and Windows (x86_64).

Add it to your `Package.swift`:

```swift
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MyGame",
    platforms: [.macOS(.v15)],
    dependencies: [
        .package(url: "https://github.com/fireblade-engine/swift-assimp.git", from: "6.0.0")
    ],
    targets: [
        .executableTarget(
            name: "MyGame",
            dependencies: [.product(name: "Assimp", package: "swift-assimp")])
    ]
)
```

> [!IMPORTANT]
> Depend on a release, not on `main`: the prebuilt libraries are attached to releases only.

---

## Quickstart

The `Assimp` module exposes the C API of Assimp unchanged:

```swift
import Assimp

func assimpVersion() -> String {
    "\(aiGetVersionMajor()).\(aiGetVersionMinor()).\(aiGetVersionPatch())"
}
```

The full API is documented in the [Assimp repository](https://github.com/assimp/assimp).

---

## Versioning

Versions follow upstream: MAJOR.MINOR is the Assimp version, and PATCH is the upstream patch × 100 plus the revision of this package. Each release names the exact upstream tag.

---

## Contributing

This project is maintained by [Christian Treffs](https://github.com/ctreffs). Report problems with the library itself [upstream](https://github.com/assimp/assimp/issues), and problems with this package [here](https://github.com/fireblade-engine/swift-assimp/issues).

How to build, test, update, and release it: [dependency repo guide](https://github.com/fireblade-engine/shared-actions/blob/main/docs/dependency-repos.md).

---

## License

The code in this repository is licensed under the MIT License. See [LICENSE](LICENSE) for details.

The packaged library keeps its own license, which your product must also follow: Assimp, 3-clause BSD License (the file also carries the license of the bundled Poly2Tri, 3-clause BSD), [LICENSES/Assimp.txt](LICENSES/Assimp.txt).
