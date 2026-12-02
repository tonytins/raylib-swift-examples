/*******************************************************************************************
*
*   raylib [core] example - input mouse
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.0, last time updated with raylib 5.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_input_mouse.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - input mouse")

var ballPosition = Vector2(x: -100.0, y: -100.0)
var ballColor = Color.darkBlue

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.h) {
        if IsCursorHidden() { ShowCursor() }
        else { HideCursor() }
    }

    ballPosition = GetMousePosition()

    if IsMouseButtonPressed(.left) { ballColor = Color.maroon }
    else if IsMouseButtonPressed(.middle) { ballColor = Color.lime }
    else if IsMouseButtonPressed(.right) { ballColor = Color.darkBlue }
    else if IsMouseButtonPressed(.side) { ballColor = Color.purple }
    else if IsMouseButtonPressed(.extra) { ballColor = Color.yellow }
    else if IsMouseButtonPressed(.forward) { ballColor = Color.orange }
    else if IsMouseButtonPressed(.back) { ballColor = Color.beige }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawCircleV(ballPosition, 40, ballColor)

        DrawText("move ball with mouse and click mouse button to change color", 10, 10, 20, .darkGray)
        DrawText("Press 'H' to toggle cursor visibility", 10, 30, 20, .darkGray)

        if IsCursorHidden() { DrawText("CURSOR HIDDEN", 20, 60, 20, .red) }
        else { DrawText("CURSOR VISIBLE", 20, 60, 20, .lime) }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
