/*******************************************************************************************
*
*   raylib [core] example - viewport scaling
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Agnis Aldiņš (@nezvers) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Agnis Aldiņš (@nezvers)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_viewport_scaling.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let RESOLUTION_COUNT = 4  // For iteration purposes and teaching example

// C adds VIEWPORT_TYPE_COUNT as a last case to count and cycle the types. CaseIterable
// counts the cases instead, and the Int raw values let the buttons step through them.
enum ViewportType: Int, CaseIterable {
    // Only upscale, useful for pixel art
    case keepAspectInteger
    case keepHeightInteger
    case keepWidthInteger
    // Can also downscale
    case keepAspect
    case keepHeight
    case keepWidth
}

// For displaying on GUI
let ViewportTypeNames = [
    "KEEP_ASPECT_INTEGER",
    "KEEP_HEIGHT_INTEGER",
    "KEEP_WIDTH_INTEGER",
    "KEEP_ASPECT",
    "KEEP_HEIGHT",
    "KEEP_WIDTH",
]

//--------------------------------------------------------------------------------------
// Module Functions Definition
//--------------------------------------------------------------------------------------
// C takes the rectangles as pointers and fills them in; inout does the same. Float(Int(x))
// truncates to a whole number, as C's (float)(int)x does.

func KeepAspectCenteredInteger(_ screenWidth: Int, _ screenHeight: Int, _ gameWidth: Int, _ gameHeight: Int, _ sourceRect: inout Rectangle, _ destRect: inout Rectangle) {
    sourceRect.x = 0.0
    sourceRect.y = Float(gameHeight)
    sourceRect.width = Float(gameWidth)
    sourceRect.height = Float(-gameHeight)

    let ratio_x = (screenWidth/gameWidth)
    let ratio_y = (screenHeight/gameHeight)
    let resizeRatio = Float((ratio_x < ratio_y) ? ratio_x : ratio_y)

    destRect.x = Float(Int((Float(screenWidth) - (Float(gameWidth)*resizeRatio))*0.5))
    destRect.y = Float(Int((Float(screenHeight) - (Float(gameHeight)*resizeRatio))*0.5))
    destRect.width = Float(Int(Float(gameWidth)*resizeRatio))
    destRect.height = Float(Int(Float(gameHeight)*resizeRatio))
}

func KeepHeightCenteredInteger(_ screenWidth: Int, _ screenHeight: Int, _ gameWidth: Int, _ gameHeight: Int, _ sourceRect: inout Rectangle, _ destRect: inout Rectangle) {
    let resizeRatio = Float(screenHeight)/Float(gameHeight)
    sourceRect.x = 0.0
    sourceRect.y = 0.0
    sourceRect.width = Float(Int(Float(screenWidth)/resizeRatio))
    sourceRect.height = Float(-gameHeight)

    destRect.x = Float(Int((Float(screenWidth) - (sourceRect.width*resizeRatio))*0.5))
    destRect.y = Float(Int((Float(screenHeight) - (Float(gameHeight)*resizeRatio))*0.5))
    destRect.width = Float(Int(sourceRect.width*resizeRatio))
    destRect.height = Float(Int(Float(gameHeight)*resizeRatio))
}

func KeepWidthCenteredInteger(_ screenWidth: Int, _ screenHeight: Int, _ gameWidth: Int, _ gameHeight: Int, _ sourceRect: inout Rectangle, _ destRect: inout Rectangle) {
    let resizeRatio = Float(screenWidth)/Float(gameWidth)
    sourceRect.x = 0.0
    sourceRect.y = 0.0
    sourceRect.width = Float(gameWidth)
    sourceRect.height = Float(Int(Float(screenHeight)/resizeRatio))

    destRect.x = Float(Int((Float(screenWidth) - (Float(gameWidth)*resizeRatio))*0.5))
    destRect.y = Float(Int((Float(screenHeight) - (sourceRect.height*resizeRatio))*0.5))
    destRect.width = Float(Int(Float(gameWidth)*resizeRatio))
    destRect.height = Float(Int(sourceRect.height*resizeRatio))

    sourceRect.height *= -1.0
}

func KeepAspectCentered(_ screenWidth: Int, _ screenHeight: Int, _ gameWidth: Int, _ gameHeight: Int, _ sourceRect: inout Rectangle, _ destRect: inout Rectangle) {
    sourceRect.x = 0.0
    sourceRect.y = Float(gameHeight)
    sourceRect.width = Float(gameWidth)
    sourceRect.height = Float(-gameHeight)

    let ratio_x = (Float(screenWidth)/Float(gameWidth))
    let ratio_y = (Float(screenHeight)/Float(gameHeight))
    let resizeRatio = (ratio_x < ratio_y ? ratio_x : ratio_y)

    destRect.x = Float(Int((Float(screenWidth) - (Float(gameWidth)*resizeRatio))*0.5))
    destRect.y = Float(Int((Float(screenHeight) - (Float(gameHeight)*resizeRatio))*0.5))
    destRect.width = Float(Int(Float(gameWidth)*resizeRatio))
    destRect.height = Float(Int(Float(gameHeight)*resizeRatio))
}

func KeepHeightCentered(_ screenWidth: Int, _ screenHeight: Int, _ gameWidth: Int, _ gameHeight: Int, _ sourceRect: inout Rectangle, _ destRect: inout Rectangle) {
    let resizeRatio = (Float(screenHeight)/Float(gameHeight))
    sourceRect.x = 0.0
    sourceRect.y = 0.0
    sourceRect.width = Float(Int(Float(screenWidth)/resizeRatio))
    sourceRect.height = Float(-gameHeight)

    destRect.x = Float(Int((Float(screenWidth) - (sourceRect.width*resizeRatio))*0.5))
    destRect.y = Float(Int((Float(screenHeight) - (Float(gameHeight)*resizeRatio))*0.5))
    destRect.width = Float(Int(sourceRect.width*resizeRatio))
    destRect.height = Float(Int(Float(gameHeight)*resizeRatio))
}

func KeepWidthCentered(_ screenWidth: Int, _ screenHeight: Int, _ gameWidth: Int, _ gameHeight: Int, _ sourceRect: inout Rectangle, _ destRect: inout Rectangle) {
    let resizeRatio = (Float(screenWidth)/Float(gameWidth))
    sourceRect.x = 0.0
    sourceRect.y = 0.0
    sourceRect.width = Float(gameWidth)
    sourceRect.height = Float(Int(Float(screenHeight)/resizeRatio))

    destRect.x = Float(Int((Float(screenWidth) - (Float(gameWidth)*resizeRatio))*0.5))
    destRect.y = Float(Int((Float(screenHeight) - (sourceRect.height*resizeRatio))*0.5))
    destRect.width = Float(Int(Float(gameWidth)*resizeRatio))
    destRect.height = Float(Int(sourceRect.height*resizeRatio))

    sourceRect.height *= -1.0
}

func ResizeRenderSize(_ viewportType: ViewportType, _ screenWidth: inout Int, _ screenHeight: inout Int, _ gameWidth: Int, _ gameHeight: Int, _ sourceRect: inout Rectangle, _ destRect: inout Rectangle, _ target: inout RenderTexture2D) {
    screenWidth = Int(GetScreenWidth())
    screenHeight = Int(GetScreenHeight())

    switch viewportType {
        case .keepAspectInteger: KeepAspectCenteredInteger(screenWidth, screenHeight, gameWidth, gameHeight, &sourceRect, &destRect)
        case .keepHeightInteger: KeepHeightCenteredInteger(screenWidth, screenHeight, gameWidth, gameHeight, &sourceRect, &destRect)
        case .keepWidthInteger: KeepWidthCenteredInteger(screenWidth, screenHeight, gameWidth, gameHeight, &sourceRect, &destRect)
        case .keepAspect: KeepAspectCentered(screenWidth, screenHeight, gameWidth, gameHeight, &sourceRect, &destRect)
        case .keepHeight: KeepHeightCentered(screenWidth, screenHeight, gameWidth, gameHeight, &sourceRect, &destRect)
        case .keepWidth: KeepWidthCentered(screenWidth, screenHeight, gameWidth, gameHeight, &sourceRect, &destRect)
    }

    UnloadRenderTexture(target)
    target = LoadRenderTexture(Int(sourceRect.width), -Int(sourceRect.height))
}

// Example how to calculate position on RenderTexture
func Screen2RenderTexturePosition(_ point: Vector2, _ textureRect: Rectangle, _ scaledRect: Rectangle) -> Vector2 {
    let relativePosition = Vector2(x: point.x - scaledRect.x, y: point.y - scaledRect.y)
    let ratio = Vector2(x: textureRect.width/scaledRect.width, y: -textureRect.height/scaledRect.height)

    return Vector2(x: relativePosition.x*ratio.x, y: relativePosition.y*ratio.x)
}

// Initialization
//---------------------------------------------------------
var screenWidth = 800
var screenHeight = 450

SetConfigFlags(.windowResizable)
InitWindow(screenWidth, screenHeight, "raylib [core] example - viewport scaling")

// Preset resolutions that could be created by subdividing screen resolution
let resolutionList = [
    Vector2(x: 64, y: 64),
    Vector2(x: 256, y: 240),
    Vector2(x: 320, y: 180),
    // 4K doesn't work with integer scaling but included for example purposes with non-integer scaling
    Vector2(x: 3840, y: 2160),
]

var resolutionIndex = 0
var gameWidth = 64
var gameHeight = 64

var target = RenderTexture2D()
var sourceRect = Rectangle()
var destRect = Rectangle()

var viewportType = ViewportType.keepAspectInteger
ResizeRenderSize(viewportType, &screenWidth, &screenHeight, gameWidth, gameHeight, &sourceRect, &destRect, &target)

// Button rectangles
let decreaseResolutionButton = Rectangle(x: 200, y: 30, width: 10, height: 10)
let increaseResolutionButton = Rectangle(x: 215, y: 30, width: 10, height: 10)
let decreaseTypeButton = Rectangle(x: 200, y: 45, width: 10, height: 10)
let increaseTypeButton = Rectangle(x: 215, y: 45, width: 10, height: 10)

let viewportTypeCount = ViewportType.allCases.count

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//----------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsWindowResized() { ResizeRenderSize(viewportType, &screenWidth, &screenHeight, gameWidth, gameHeight, &sourceRect, &destRect, &target) }

    let mousePosition = GetMousePosition()
    let mousePressed = IsMouseButtonPressed(.left)

    // Check buttons and rescale
    if CheckCollisionPointRec(mousePosition, decreaseResolutionButton) && mousePressed {
        resolutionIndex = (resolutionIndex + RESOLUTION_COUNT - 1)%RESOLUTION_COUNT
        gameWidth = Int(resolutionList[resolutionIndex].x)
        gameHeight = Int(resolutionList[resolutionIndex].y)
        ResizeRenderSize(viewportType, &screenWidth, &screenHeight, gameWidth, gameHeight, &sourceRect, &destRect, &target)
    }

    if CheckCollisionPointRec(mousePosition, increaseResolutionButton) && mousePressed {
        resolutionIndex = (resolutionIndex + 1)%RESOLUTION_COUNT
        gameWidth = Int(resolutionList[resolutionIndex].x)
        gameHeight = Int(resolutionList[resolutionIndex].y)
        ResizeRenderSize(viewportType, &screenWidth, &screenHeight, gameWidth, gameHeight, &sourceRect, &destRect, &target)
    }

    // The raw value always lands in range, so the force unwraps can't fail.
    if CheckCollisionPointRec(mousePosition, decreaseTypeButton) && mousePressed {
        viewportType = ViewportType(rawValue: (viewportType.rawValue + viewportTypeCount - 1)%viewportTypeCount)!
        ResizeRenderSize(viewportType, &screenWidth, &screenHeight, gameWidth, gameHeight, &sourceRect, &destRect, &target)
    }

    if CheckCollisionPointRec(mousePosition, increaseTypeButton) && mousePressed {
        viewportType = ViewportType(rawValue: (viewportType.rawValue + 1)%viewportTypeCount)!
        ResizeRenderSize(viewportType, &screenWidth, &screenHeight, gameWidth, gameHeight, &sourceRect, &destRect, &target)
    }

    let textureMousePosition = Screen2RenderTexturePosition(mousePosition, sourceRect, destRect)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // Draw our scene to the render texture
    BeginTextureMode(target)
        ClearBackground(.white)
        DrawCircleV(textureMousePosition, 20.0, .lime)
    EndTextureMode()

    // Draw render texture to main framebuffer
    BeginDrawing()
        ClearBackground(.black)

        // Draw our render texture with rotation applied
        DrawTexturePro(target.texture, sourceRect, destRect, Vector2(x: 0.0, y: 0.0), 0.0, .white)

        // Draw Native resolution (GUI or anything)
        // Draw info box
        let infoRect = Rectangle(x: 5, y: 5, width: 330, height: 105)
        DrawRectangleRec(infoRect, Fade(.lightGray, 0.7))
        DrawRectangleLinesEx(infoRect, 1, .blue)

        DrawText("Window Resolution: \(screenWidth) x \(screenHeight)", 15, 15, 10, .black)
        DrawText("Game Resolution: \(gameWidth) x \(gameHeight)", 15, 30, 10, .black)

        DrawText("Type: \(ViewportTypeNames[viewportType.rawValue])", 15, 45, 10, .black)
        let scaleRatio = Vector2(x: destRect.width/sourceRect.width, y: -destRect.height/sourceRect.height)
        if scaleRatio.x < 0.001 || scaleRatio.y < 0.001 { DrawText("Scale ratio: INVALID", 15, 60, 10, .black) }
        else { DrawText(TextFormat("Scale ratio: %.2f x %.2f", scaleRatio.x, scaleRatio.y), 15, 60, 10, .black) }

        DrawText(TextFormat("Source size: %.2f x %.2f", sourceRect.width, -sourceRect.height), 15, 75, 10, .black)
        DrawText(TextFormat("Destination size: %.2f x %.2f", destRect.width, destRect.height), 15, 90, 10, .black)

        // Draw buttons
        DrawRectangleRec(decreaseTypeButton, .skyBlue)
        DrawRectangleRec(increaseTypeButton, .skyBlue)
        DrawRectangleRec(decreaseResolutionButton, .skyBlue)
        DrawRectangleRec(increaseResolutionButton, .skyBlue)
        DrawText("<", Int(decreaseTypeButton.x) + 3, Int(decreaseTypeButton.y) + 1, 10, .black)
        DrawText(">", Int(increaseTypeButton.x) + 3, Int(increaseTypeButton.y) + 1, 10, .black)
        DrawText("<", Int(decreaseResolutionButton.x) + 3, Int(decreaseResolutionButton.y) + 1, 10, .black)
        DrawText(">", Int(increaseResolutionButton.x) + 3, Int(increaseResolutionButton.y) + 1, 10, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//----------------------------------------------------------------------------------
UnloadRenderTexture(target)  // Unload render texture (the C example leaves this out)

CloseWindow()  // Close window and OpenGL context
//----------------------------------------------------------------------------------
