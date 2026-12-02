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
    ("window-should-close", "Sources/Core/WindowShouldClose"),
    ("window-letterbox", "Sources/Core/WindowLetterbox"),
    ("smooth-pixelperfect", "Sources/Core/SmoothPixelperfect"),
    ("input-gestures", "Sources/Core/InputGestures"),
    ("2d-camera-mouse-zoom", "Sources/Core/2DCameraMouseZoom"),
    ("2d-camera-split-screen", "Sources/Core/2DCameraSplitScreen"),
    ("3d-camera-split-screen", "Sources/Core/3DCameraSplitScreen"),
    ("custom-frame-control", "Sources/Core/CustomFrameControl"),
    ("drop-files", "Sources/Core/DropFiles"),
    ("basic-shapes", "Sources/Shapes/BasicShapes"),
    ("bouncing-ball", "Sources/Shapes/BouncingBall"),
    ("colors-palette", "Sources/Shapes/ColorsPalette"),
    ("collision-area", "Sources/Shapes/CollisionArea"),
    ("logo-raylib", "Sources/Shapes/LogoRaylib"),
    ("simple-particles", "Sources/Shapes/SimpleParticles"),
    ("lines-bezier", "Sources/Shapes/LinesBezier"),
    ("dashed-line", "Sources/Shapes/DashedLine"),
    ("mouse-trail", "Sources/Shapes/MouseTrail"),
    ("rectangle-scaling", "Sources/Shapes/RectangleScaling"),
    ("math-angle-rotation", "Sources/Shapes/MathAngleRotation"),
    ("following-eyes", "Sources/Shapes/FollowingEyes"),
    ("vector-angle", "Sources/Shapes/VectorAngle"),
    ("ellipse-collision", "Sources/Shapes/EllipseCollision"),
    ("lines-drawing", "Sources/Shapes/LinesDrawing"),
    ("starfield-effect", "Sources/Shapes/StarfieldEffect"),
    ("format-text", "Sources/Text/FormatText"),
    ("input-box", "Sources/Text/InputBox"),
    ("writing-anim", "Sources/Text/WritingAnim"),
]

// A target's module name comes from its name, with characters a Swift identifier can't hold
// turned into underscores, so 2d-camera-split-screen and 3d-camera-split-screen would both
// become _d_camera_split_screen. Each target is named after its path instead (Sources/Core/
// 2DCameraSplitScreen becomes Core2DCameraSplitScreen), and an executable product carries
// the example's name.
func targetName(_ path: String) -> String {
    path.split(separator: "/").dropFirst().joined()
}

let package = Package(
    name: "raylib-swift-examples",
    products: examples.map { example in
        .executable(name: example.name, targets: [targetName(example.path)])
    },
    dependencies: [
        // Tracks main so the examples follow raylib-swift's quarterly raylib updates.
        .package(url: "https://github.com/tonytins/raylib-swift", branch: "main"),
    ],
    targets: examples.map { example in
        .executableTarget(
            name: targetName(example.path),
            dependencies: [.product(name: "Raylib", package: "raylib-swift")],
            path: example.path
        )
    }
)
