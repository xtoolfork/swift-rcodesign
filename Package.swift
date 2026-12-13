// swift-tools-version: 6.2

import PackageDescription

#if os(Windows)
// Built locally: `cargo build --release --target x86_64-pc-windows-msvc`, merged
// with the windows-targets import libraries into one archive.
let rcodesignBinary: Target = {
    let env = Context.environment
    if let url = env["XTOOL_RCODESIGN_URL"], let checksum = env["XTOOL_RCODESIGN_SHA256"] {
        return .binaryTarget(name: "RCodesignBinary", url: url, checksum: checksum)
    }
    return .binaryTarget(
        name: "RCodesignBinary",
        path: "out/RCodesignBinary.artifactbundle"
    )
}()
#else
let rcodesignBinary: Target = .binaryTarget(
    name: "RCodesignBinary",
    url: "https://github.com/xtool-org/swift-rcodesign/releases/download/source-0.2.0/RCodesignBinary.artifactbundle.zip",
    checksum: "78735ce9e52740a67f1fffc8aa48c97578824fb87cc4a76ca1fc59d9197197e2"
)
#endif

let package = Package(
    name: "swift-rcodesign",
    platforms: [.macOS(.v11), .iOS(.v15)],
    products: [
        .library(name: "RCodesign", targets: ["RCodesign"])
    ],
    targets: [
        .target(
            name: "RCodesign",
            dependencies: ["RCodesignBinary"],
            linkerSettings: [
                .linkedFramework("Security", .when(platforms: [.macOS, .iOS])),
                .linkedFramework("CoreFoundation", .when(platforms: [.macOS, .iOS])),
                .linkedLibrary("iconv", .when(platforms: [.macOS, .iOS])),
                .linkedLibrary("dl", .when(platforms: [.linux])),
                .linkedLibrary("pthread", .when(platforms: [.linux])),
                .linkedLibrary("m", .when(platforms: [.linux])),
                .linkedLibrary("rt", .when(platforms: [.linux])),
                .linkedLibrary("util", .when(platforms: [.linux])),
                // What the Rust staticlib needs on Windows (`--print native-static-libs`).
                .linkedLibrary("bcrypt", .when(platforms: [.windows])),
                .linkedLibrary("advapi32", .when(platforms: [.windows])),
                .linkedLibrary("ntdll", .when(platforms: [.windows])),
                .linkedLibrary("userenv", .when(platforms: [.windows])),
                .linkedLibrary("ws2_32", .when(platforms: [.windows])),
                .linkedLibrary("dbghelp", .when(platforms: [.windows])),
                .linkedLibrary("legacy_stdio_definitions", .when(platforms: [.windows]))
            ]
        ),
        rcodesignBinary,
        .testTarget(name: "RCodesignTests", dependencies: ["RCodesign"])
    ]
)

