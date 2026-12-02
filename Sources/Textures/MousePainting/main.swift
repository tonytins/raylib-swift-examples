/*******************************************************************************************
*
*   raylib [textures] example - mouse painting
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 3.0, last time updated with raylib 3.0
*
*   Example contributed by Chris Dill (@MysteriousSpace) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Chris Dill (@MysteriousSpace) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_mouse_painting.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_COLORS_COUNT = 23  // Number of colors available

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - mouse painting")

// Colors to choose from
let colors: [Color] = [
    .rayWhite, .yellow, .gold, .orange, .pink, .red, .maroon, .green, .lime, .darkGreen,
    .skyBlue, .blue, .darkBlue, .purple, .violet, .darkPurple, .beige, .brown, .darkBrown,
    .lightGray, .gray, .darkGray, .black,
]

// Define colorsRecs data (for every rectangle)
var colorsRecs = Array(repeating: Rectangle(), count: MAX_COLORS_COUNT)

for i in 0..<MAX_COLORS_COUNT {
    colorsRecs[i].x = 10 + 30.0*Float(i) + 2*Float(i)
    colorsRecs[i].y = 10
    colorsRecs[i].width = 30
    colorsRecs[i].height = 30
}

var colorSelected = 0
var colorSelectedPrev: Int = colorSelected
var colorMouseHover = 0
var brushSize: Float = 20.0
var mouseWasPressed = false

let btnSaveRec = Rectangle(x: 750, y: 10, width: 40, height: 30)
var btnSaveMouseHover = false
var showSaveMessage = false
var saveMessageCounter = 0

// Create a RenderTexture2D to use as a canvas
let target: RenderTexture2D = LoadRenderTexture(screenWidth, screenHeight)

// Clear render texture before entering the game loop
BeginTextureMode(target)
ClearBackground(colors[0])
EndTextureMode()

SetTargetFPS(120)  // Set our game to run at 120 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let mousePos: Vector2 = GetMousePosition()

    // Move between colors with keys
    if IsKeyPressed(.right) { colorSelected += 1 }
    else if IsKeyPressed(.left) { colorSelected -= 1 }

    if colorSelected >= MAX_COLORS_COUNT { colorSelected = MAX_COLORS_COUNT - 1 }
    else if colorSelected < 0 { colorSelected = 0 }

    // Choose color with mouse
    for i in 0..<MAX_COLORS_COUNT {
        if CheckCollisionPointRec(mousePos, colorsRecs[i]) {
            colorMouseHover = i
            break
        } else { colorMouseHover = -1 }
    }

    if (colorMouseHover >= 0) && IsMouseButtonPressed(.left) {
        colorSelected = colorMouseHover
        colorSelectedPrev = colorSelected
    }

    // Change brush size
    brushSize += GetMouseWheelMove()*5
    if brushSize < 2 { brushSize = 2 }
    if brushSize > 50 { brushSize = 50 }

    if IsKeyPressed(.c) {
        // Clear render texture to clear color
        BeginTextureMode(target)
        ClearBackground(colors[0])
        EndTextureMode()
    }

    if IsMouseButtonDown(.left) || (GetGestureDetected() == Gesture.drag) {
        // Paint circle into render texture
        // NOTE: To avoid discontinuous circles, we could store
        // previous-next mouse points and just draw a line using brush size
        BeginTextureMode(target)
        if mousePos.y > 50 { DrawCircle(Int(mousePos.x), Int(mousePos.y), brushSize, colors[colorSelected]) }
        EndTextureMode()
    }

    if IsMouseButtonDown(.right) {
        if !mouseWasPressed {
            colorSelectedPrev = colorSelected
            colorSelected = 0
        }

        mouseWasPressed = true

        // Erase circle from render texture
        BeginTextureMode(target)
        if mousePos.y > 50 { DrawCircle(Int(mousePos.x), Int(mousePos.y), brushSize, colors[0]) }
        EndTextureMode()
    } else if IsMouseButtonReleased(.right) && mouseWasPressed {
        colorSelected = colorSelectedPrev
        mouseWasPressed = false
    }

    // Check mouse hover save button
    if CheckCollisionPointRec(mousePos, btnSaveRec) { btnSaveMouseHover = true }
    else { btnSaveMouseHover = false }

    // Image saving logic
    // NOTE: Saving painted texture to a default named image
    if (btnSaveMouseHover && IsMouseButtonReleased(.left)) || IsKeyPressed(.s) {
        var image: Image = LoadImageFromTexture(target.texture)
        ImageFlipVertical(&image)
        ExportImage(image, "my_amazing_texture_painting.png")
        UnloadImage(image)
        showSaveMessage = true
    }

    if showSaveMessage {
        // On saving, show a full screen message for 2 seconds
        saveMessageCounter += 1
        if saveMessageCounter > 240 {
            showSaveMessage = false
            saveMessageCounter = 0
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

    ClearBackground(.rayWhite)

    // NOTE: Render texture must be y-flipped due to default OpenGL coordinates (left-bottom)
    DrawTextureRec(target.texture, Rectangle(x: 0, y: 0, width: Float(target.texture.width), height: Float(-target.texture.height)), Vector2(x: 0, y: 0), .white)

    // Draw drawing circle for reference
    if mousePos.y > 50 {
        if IsMouseButtonDown(.right) { DrawCircleLines(Int(mousePos.x), Int(mousePos.y), brushSize, .gray) }
        else { DrawCircle(GetMouseX(), GetMouseY(), brushSize, colors[colorSelected]) }
    }

    // Draw top panel
    DrawRectangle(0, 0, GetScreenWidth(), 50, .rayWhite)
    DrawLine(0, 50, GetScreenWidth(), 50, .lightGray)

    // Draw color selection rectangles
    for i in 0..<MAX_COLORS_COUNT { DrawRectangleRec(colorsRecs[i], colors[i]) }
    DrawRectangleLines(10, 10, 30, 30, .lightGray)

    if colorMouseHover >= 0 { DrawRectangleRec(colorsRecs[colorMouseHover], Fade(.white, 0.6)) }

    DrawRectangleLinesEx(Rectangle(x: colorsRecs[colorSelected].x - 2, y: colorsRecs[colorSelected].y - 2, width: colorsRecs[colorSelected].width + 4, height: colorsRecs[colorSelected].height + 4), 2, .black)

    // Draw save image button
    DrawRectangleLinesEx(btnSaveRec, 2, btnSaveMouseHover ? Color.red : Color.black)
    DrawText("SAVE!", 755, 20, 10, btnSaveMouseHover ? Color.red : Color.black)

    // Draw save image message
    if showSaveMessage {
        DrawRectangle(0, 0, GetScreenWidth(), GetScreenHeight(), Fade(.rayWhite, 0.8))
        DrawRectangle(0, 150, GetScreenWidth(), 80, .black)
        DrawText("IMAGE SAVED!", 150, 180, 20, .rayWhite)
    }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(target)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
