/*******************************************************************************************
*
*   raylib [core] example - random values
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.1, last time updated with raylib 1.1
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_random_values.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - random values")

// SetRandomSeed(0xaabbccff);   // Set a custom random seed if desired, by default: "time(NULL)"

var randValue: Int = GetRandomValue(-8, 5)  // Get a random integer number between -8 and 5 (both included)

var framesCounter: UInt32 = 0  // Variable used to count frames

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    framesCounter += 1

    // Every two seconds (120 frames) a new random value is generated
    if ((framesCounter/120)%2) == 1 {
        randValue = GetRandomValue(-8, 5)
        framesCounter = 0
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("Every 2 seconds a new random value is generated:", 130, 100, 20, .maroon)

        DrawText("\(randValue)", 360, 180, 80, .lightGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
