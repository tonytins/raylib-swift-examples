/*******************************************************************************************
*
*   raylib [core] example - scissor test
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.0
*
*   Example contributed by Chris Dill (@MysteriousSpace) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Chris Dill (@MysteriousSpace)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_scissor_test.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - scissor test")

var scissorArea = Rectangle(x: 0, y: 0, width: 300, height: 300)
var scissorMode = true

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.s) { scissorMode = !scissorMode }

    // Centre the scissor area around the mouse position
    // GetMouseX() returns Int32, which Swift won't mix with Float.
    scissorArea.x = Float(GetMouseX()) - scissorArea.width/2
    scissorArea.y = Float(GetMouseY()) - scissorArea.height/2
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if scissorMode { BeginScissorMode(Int(scissorArea.x), Int(scissorArea.y), Int(scissorArea.width), Int(scissorArea.height)) }

        // Draw full screen rectangle and some text
        // NOTE: Only part defined by scissor area will be rendered
        DrawRectangle(0, 0, GetScreenWidth(), GetScreenHeight(), .red)
        DrawText("Move the mouse around to reveal this text!", 190, 200, 20, .lightGray)

        if scissorMode { EndScissorMode() }

        DrawRectangleLinesEx(scissorArea, 1, .black)
        DrawText("Press S to toggle scissor test", 10, 10, 20, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
