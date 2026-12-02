/*******************************************************************************************
*
*   raylib [core] example - window should close
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 4.2, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2013-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_window_should_close.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - window should close")

SetExitKey(.null)  // Disable KEY_ESCAPE to close window, X-button still works

var exitWindowRequested = false  // Flag to request window to exit
var exitWindow = false  // Flag to set window to exit

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !exitWindow {
    // Update
    //----------------------------------------------------------------------------------
    // Detect if X-button or KEY_ESCAPE have been pressed to close window
    if WindowShouldClose() || IsKeyPressed(.escape) { exitWindowRequested = true }

    if exitWindowRequested {
        // A request for close window has been issued, we can save data before closing
        // or just show a message asking for confirmation

        if IsKeyPressed(.y) { exitWindow = true }
        else if IsKeyPressed(.n) { exitWindowRequested = false }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if exitWindowRequested {
            DrawRectangle(0, 100, screenWidth, 200, .black)
            DrawText("Are you sure you want to exit program? [Y/N]", 40, 180, 30, .white)
        } else { DrawText("Try to close the window to get confirmation message!", 120, 200, 20, .lightGray) }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
