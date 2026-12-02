// swift-tools-version: 6.1

import PackageDescription

// raylib's examples, ported to raylib-swift. Each one is an executable named after
// raylib's example without its category prefix (core_basic_window becomes basic-window),
// keeping the prefix only where two categories share a name (textures-logo-raylib),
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
    ("2d-camera-platformer", "Sources/Core/2DCameraPlatformer"),
    ("3d-camera-fps", "Sources/Core/3DCameraFps"),
    ("3d-camera-first-person", "Sources/Core/3DCameraFirstPerson"),
    ("input-virtual-controls", "Sources/Core/InputVirtualControls"),
    ("random-sequence", "Sources/Core/RandomSequence"),
    ("monitor-detector", "Sources/Core/MonitorDetector"),
    ("input-actions", "Sources/Core/InputActions"),
    ("undo-redo", "Sources/Core/UndoRedo"),
    ("viewport-scaling", "Sources/Core/ViewportScaling"),
    ("keyboard-testbed", "Sources/Core/KeyboardTestbed"),
    ("input-gestures-testbed", "Sources/Core/InputGesturesTestbed"),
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
    ("logo-raylib-anim", "Sources/Shapes/LogoRaylibAnim"),
    ("double-pendulum", "Sources/Shapes/DoublePendulum"),
    ("clock-of-clocks", "Sources/Shapes/ClockOfClocks"),
    ("ball-physics", "Sources/Shapes/BallPhysics"),
    ("bullet-hell", "Sources/Shapes/BulletHell"),
    ("penrose-tile", "Sources/Shapes/PenroseTile"),
    ("digital-clock", "Sources/Shapes/DigitalClock"),
    ("format-text", "Sources/Text/FormatText"),
    ("input-box", "Sources/Text/InputBox"),
    ("writing-anim", "Sources/Text/WritingAnim"),
    ("words-alignment", "Sources/Text/WordsAlignment"),
    ("rectangle-bounds", "Sources/Text/RectangleBounds"),
    ("inline-styling", "Sources/Text/InlineStyling"),
    ("strings-management", "Sources/Text/StringsManagement"),
    ("font-loading", "Sources/Text/FontLoading"),
    ("font-spritefont", "Sources/Text/FontSpritefont"),
    ("sprite-fonts", "Sources/Text/SpriteFonts"),
    ("font-filters", "Sources/Text/FontFilters"),
    ("font-sdf", "Sources/Text/FontSdf"),
    ("codepoints-loading", "Sources/Text/CodepointsLoading"),
    ("unicode-ranges", "Sources/Text/UnicodeRanges"),
    ("unicode-emojis", "Sources/Text/UnicodeEmojis"),
    ("3d-drawing", "Sources/Text/3DDrawing"),
    ("textures-logo-raylib", "Sources/Textures/LogoRaylib"),
    ("image-loading", "Sources/Textures/ImageLoading"),
    ("image-rotate", "Sources/Textures/ImageRotate"),
    ("to-image", "Sources/Textures/ToImage"),
    ("srcrec-dstrec", "Sources/Textures/SrcrecDstrec"),
    ("sprite-animation", "Sources/Textures/SpriteAnimation"),
    ("background-scrolling", "Sources/Textures/BackgroundScrolling"),
    ("blend-modes", "Sources/Textures/BlendModes"),
    ("bunnymark", "Sources/Textures/Bunnymark"),
    ("image-drawing", "Sources/Textures/ImageDrawing"),
    ("image-generation", "Sources/Textures/ImageGeneration"),
    ("image-channel", "Sources/Textures/ImageChannel"),
    ("image-text", "Sources/Textures/ImageText"),
    ("image-processing", "Sources/Textures/ImageProcessing"),
    ("image-kernel", "Sources/Textures/ImageKernel"),
    ("npatch-drawing", "Sources/Textures/NpatchDrawing"),
    ("particles-blending", "Sources/Textures/ParticlesBlending"),
    ("raw-data", "Sources/Textures/RawData"),
    ("polygon-drawing", "Sources/Textures/PolygonDrawing"),
]

// A target's module name comes from its name, with characters a Swift identifier can't hold
// turned into underscores, so 2d-camera-split-screen and 3d-camera-split-screen would both
// become _d_camera_split_screen. Each target is named after its path instead (Sources/Core/
// 2DCameraSplitScreen becomes Core2DCameraSplitScreen), and an executable product carries
// the example's name.
// Examples that load files keep them in a resources folder next to main.swift, copied as is
// into the example's bundle and found with Bundle.module. See "Resources" in the README.
let examplesWithResources: Set<String> = [
    "Sources/Text/FontLoading",
    "Sources/Text/FontSpritefont",
    "Sources/Text/SpriteFonts",
    "Sources/Text/FontFilters",
    "Sources/Text/FontSdf",
    "Sources/Text/CodepointsLoading",
    "Sources/Text/UnicodeRanges",
    "Sources/Text/UnicodeEmojis",
    "Sources/Text/3DDrawing",
    "Sources/Textures/LogoRaylib",
    "Sources/Textures/ImageLoading",
    "Sources/Textures/ImageRotate",
    "Sources/Textures/ToImage",
    "Sources/Textures/SrcrecDstrec",
    "Sources/Textures/SpriteAnimation",
    "Sources/Textures/BackgroundScrolling",
    "Sources/Textures/BlendModes",
    "Sources/Textures/Bunnymark",
    "Sources/Textures/ImageDrawing",
    "Sources/Textures/ImageChannel",
    "Sources/Textures/ImageText",
    "Sources/Textures/ImageProcessing",
    "Sources/Textures/ImageKernel",
    "Sources/Textures/NpatchDrawing",
    "Sources/Textures/ParticlesBlending",
    "Sources/Textures/RawData",
    "Sources/Textures/PolygonDrawing",
]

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
            path: example.path,
            resources: examplesWithResources.contains(example.path) ? [.copy("resources")] : nil
        )
    }
)
