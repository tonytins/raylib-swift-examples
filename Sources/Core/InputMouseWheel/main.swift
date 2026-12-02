/*******************************************************************************************
*
*   raylib [core] example - input mouse wheel
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.1, last time updated with raylib 1.3
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_input_mouse_wheel.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

// Foundation for String(format:), which stands in for raylib's TextFormat.
import Foundation
import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - input mouse wheel")

var boxPositionY = screenHeight/2 - 40
let scrollSpeed = 4  // Scrolling speed in pixels

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // C multiplies the int by the float on its own; Swift needs Float(scrollSpeed).
    boxPositionY -= Int(GetMouseWheelMove()*Float(scrollSpeed))
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawRectangle(screenWidth/2 - 40, boxPositionY, 80, 80, .maroon)

        DrawText("Use mouse wheel to move the cube up and down!", 10, 10, 20, .gray)
        // %i reads a 32-bit C int, and Swift's Int is 64-bit, so pass an Int32.
        DrawText(String(format: "Box position Y: %03i", Int32(boxPositionY)), 10, 40, 20, .lightGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
