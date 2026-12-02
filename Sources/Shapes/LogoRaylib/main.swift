/*******************************************************************************************
*
*   raylib [shapes] example - logo raylib
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.0, last time updated with raylib 1.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_logo_raylib.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - logo raylib")

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // TODO: Update your variables here
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawRectangle(screenWidth/2 - 128, screenHeight/2 - 128, 256, 256, .black)
        DrawRectangle(screenWidth/2 - 112, screenHeight/2 - 112, 224, 224, .rayWhite)
        DrawText("raylib", screenWidth/2 - 44, screenHeight/2 + 48, 50, .black)

        DrawText("this is NOT a texture!", 350, 370, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
