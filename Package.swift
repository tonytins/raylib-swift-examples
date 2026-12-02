// swift-tools-version: 6.0

import PackageDescription

// raylib's examples, ported to raylib-swift. Each one is an executable named after
// raylib's example without its category prefix (core_basic_window becomes basic-window),
// with its source under Sources/<Category>/<Name>.
let examples: [(name: String, path: String)] = [
    ("basic-window", "Sources/Core/BasicWindow"),
    ("delta-time", "Sources/Core/DeltaTime"),
    ("input-keys", "Sources/Core/InputKeys"),
    ("input-mouse", "Sources/Core/InputMouse"),
    ("input-mouse-wheel", "Sources/Core/InputMouseWheel"),
]

let package = Package(
    name: "raylib-swift-examples",
    dependencies: [
        // Built against the raylib-swift checkout this repo lives in while it's developed
        // there. Switches to the GitHub URL when it moves to its own repository.
        .package(path: ".."),
    ],
    targets: examples.map { example in
        .executableTarget(
            name: example.name,
            dependencies: [.product(name: "Raylib", package: "raylib-swift")],
            path: example.path
        )
    }
)
