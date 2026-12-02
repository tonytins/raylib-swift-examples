/*******************************************************************************************
*
*   raylib [shapes] example - lines drawing
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 5.6
*
*   Example contributed by Robin (@RobinsAviary) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Robin (@RobinsAviary)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_lines_drawing.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - lines drawing")

// Hint text that shows before you click the screen
var startText = true

// The mouse's position on the previous frame
var mousePositionPrevious: Vector2 = GetMousePosition()

// The canvas to draw lines on
let canvas = LoadRenderTexture(screenWidth, screenHeight)

// The line's thickness
var lineThickness: Float = 8.0
// The lines hue (in HSV, from 0-360)
var lineHue: Float = 0.0

// Clear the canvas to the background color
BeginTextureMode(canvas)
    ClearBackground(.rayWhite)
EndTextureMode()

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Disable the hint text once the user clicks
    if IsMouseButtonPressed(.left) && startText { startText = false }

    // Clear the canvas when the user middle-clicks
    if IsMouseButtonPressed(.middle) {
        BeginTextureMode(canvas)
            ClearBackground(.rayWhite)
        EndTextureMode()
    }

    // Store whether the left and right buttons are down
    let leftButtonDown = IsMouseButtonDown(.left)
    let rightButtonDown = IsMouseButtonDown(.right)

    if leftButtonDown || rightButtonDown {
        // The color for the line
        var drawColor = Color.white

        if leftButtonDown {
            // Increase the hue value by the distance our cursor has moved since the last frame (divided by 3)
            lineHue += Vector2Distance(mousePositionPrevious, GetMousePosition())/3.0

            // While the hue is >=360, subtract it to bring it down into the range 0-360
            // This is more visually accurate than resetting to zero
            while lineHue >= 360.0 { lineHue -= 360.0 }

            // Create the final color
            drawColor = ColorFromHSV(lineHue, 1.0, 1.0)
        } else if rightButtonDown { drawColor = Color.rayWhite }  // Use the background color as an "eraser"

        // Draw the line onto the canvas
        BeginTextureMode(canvas)
            // Circles act as "caps", smoothing corners
            DrawCircleV(mousePositionPrevious, lineThickness/2.0, drawColor)
            DrawCircleV(GetMousePosition(), lineThickness/2.0, drawColor)
            DrawLineEx(mousePositionPrevious, GetMousePosition(), lineThickness, drawColor)
        EndTextureMode()
    }

    // Update line thickness based on mousewheel
    lineThickness += GetMouseWheelMove()
    lineThickness = Clamp(lineThickness, 1.0, 500.0)

    // Update mouse's previous position
    mousePositionPrevious = GetMousePosition()
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        // Draw the render texture to the screen, flipped vertically to make it appear top-side up
        DrawTextureRec(canvas.texture, Rectangle(x: 0.0, y: 0.0, width: Float(canvas.texture.width), height: Float(-canvas.texture.height)), Vector2Zero(), .white)

        // Draw the preview circle
        if !leftButtonDown { DrawCircleLinesV(GetMousePosition(), lineThickness/2.0, Color(r: 127, g: 127, b: 127, a: 127)) }

        // Draw the hint text
        if startText { DrawText("try clicking and dragging!", 275, 215, 20, .lightGray) }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(canvas)  // Unload the canvas render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
