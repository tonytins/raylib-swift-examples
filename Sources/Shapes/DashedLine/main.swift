/*******************************************************************************************
*
*   raylib [shapes] example - dashed line
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Luís Almeida (@luis605)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Luís Almeida (@luis605)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_dashed_line.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - dashed line")

// Line Properties
var lineStartPosition = Vector2(x: 20.0, y: 50.0)
var lineEndPosition = Vector2(x: 780.0, y: 400.0)
var dashLength: Float = 25.0
var blankLength: Float = 15.0

// Color selection
let lineColors: [Color] = [.red, .orange, .gold, .green, .blue, .violet, .pink, .black]
var colorIndex = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    lineEndPosition = GetMousePosition()  // Line endpoint follows the mouse

    // Change Dash Length (UP/DOWN arrows)
    if IsKeyDown(.up) { dashLength += 1.0 }
    if IsKeyDown(.down) && dashLength > 1.0 { dashLength -= 1.0 }

    // Change Space Length (LEFT/RIGHT arrows)
    if IsKeyDown(.right) { blankLength += 1.0 }
    if IsKeyDown(.left) && blankLength > 1.0 { blankLength -= 1.0 }

    // Cycle through colors ('C' key)
    if IsKeyPressed(.c) { colorIndex = (colorIndex + 1)%lineColors.count }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw the dashed line with the current properties
        DrawLineDashed(lineStartPosition, lineEndPosition, Int(dashLength), Int(blankLength), lineColors[colorIndex])

        // Draw UI and Instructions
        DrawRectangle(5, 5, 265, 95, Fade(.skyBlue, 0.5))
        DrawRectangleLines(5, 5, 265, 95, .blue)

        DrawText("CONTROLS:", 15, 15, 10, .black)
        DrawText("UP/DOWN: Change Dash Length", 15, 35, 10, .black)
        DrawText("LEFT/RIGHT: Change Space Length", 15, 55, 10, .black)
        DrawText("C: Cycle Color", 15, 75, 10, .black)

        DrawText(TextFormat("Dash: %.0f | Space: %.0f", dashLength, blankLength), 15, 115, 10, .darkGray)

        DrawFPS(screenWidth - 80, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
