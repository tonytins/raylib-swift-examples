// swift-tools-version: 6.1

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
    ("2d-camera", "Sources/Core/2DCamera"),
    ("3d-camera-free", "Sources/Core/3DCameraFree"),
    ("3d-camera-mode", "Sources/Core/3DCameraMode"),
    ("3d-picking", "Sources/Core/3DPicking"),
    ("basic-screen-manager", "Sources/Core/BasicScreenManager"),
    ("random-values", "Sources/Core/RandomValues"),
    ("render-texture", "Sources/Core/RenderTexture"),
    ("scissor-test", "Sources/Core/ScissorTest"),
    ("window-flags", "Sources/Core/WindowFlags"),
    ("world-screen", "Sources/Core/WorldScreen"),
    ("basic-shapes", "Sources/Shapes/BasicShapes"),
    ("bouncing-ball", "Sources/Shapes/BouncingBall"),
    ("colors-palette", "Sources/Shapes/ColorsPalette"),
    ("collision-area", "Sources/Shapes/CollisionArea"),
    ("logo-raylib", "Sources/Shapes/LogoRaylib"),
    ("simple-particles", "Sources/Shapes/SimpleParticles"),
    ("format-text", "Sources/Text/FormatText"),
    ("input-box", "Sources/Text/InputBox"),
    ("writing-anim", "Sources/Text/WritingAnim"),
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
