#if canImport(CAssimp)
@_exported import CAssimp
#elseif canImport(CAssimpSystem)
@_exported import CAssimpSystem
#else
#error("Assimp is not supported on this platform")
#endif
