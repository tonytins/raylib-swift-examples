/*******************************************************************************************
*
*   raylib [text] example - writing anim
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.4, last time updated with raylib 1.4
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2016-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_writing_anim.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - writing anim")

let message = "This sample illustrates a text writing\nanimation effect! Check it out! ;)"

var framesCounter = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyDown(.space) { framesCounter += 8 }
    else { framesCounter += 1 }

    if IsKeyPressed(.enter) { framesCounter = 0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText(TextSubtext(message, 0, framesCounter/10), 210, 160, 20, .maroon)

        DrawText("PRESS [ENTER] to RESTART!", 240, 260, 20, .lightGray)
        DrawText("HOLD [SPACE] to SPEED UP!", 239, 300, 20, .lightGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
