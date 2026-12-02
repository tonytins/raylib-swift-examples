/*******************************************************************************************
*
*   raylib [core] example - basic screen manager
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   NOTE: This example illustrates a very simple screen manager based on a states machines
*
*   Example originally created with raylib 4.0, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_basic_screen_manager.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

//------------------------------------------------------------------------------------------
// Types and Structures Definition
//------------------------------------------------------------------------------------------
// A Swift enum, so the switches below must cover every screen and need no default.
enum GameScreen { case logo, title, gameplay, ending }

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - basic screen manager")

var currentScreen = GameScreen.logo

// TODO: Initialize all required variables and load all required data here!

var framesCounter = 0  // Useful to count frames

SetTargetFPS(60)  // Set desired framerate (frames-per-second)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    switch currentScreen {
        case .logo:
            // TODO: Update LOGO screen variables here!

            framesCounter += 1  // Count frames

            // Wait for 2 seconds (120 frames) before jumping to TITLE screen
            if framesCounter > 120 {
                currentScreen = .title
            }
        case .title:
            // TODO: Update TITLE screen variables here!

            // Press enter to change to GAMEPLAY screen
            if IsKeyPressed(.enter) || IsGestureDetected(.tap) {
                currentScreen = .gameplay
            }
        case .gameplay:
            // TODO: Update GAMEPLAY screen variables here!

            // Press enter to change to ENDING screen
            if IsKeyPressed(.enter) || IsGestureDetected(.tap) {
                currentScreen = .ending
            }
        case .ending:
            // TODO: Update ENDING screen variables here!

            // Press enter to return to TITLE screen
            if IsKeyPressed(.enter) || IsGestureDetected(.tap) {
                currentScreen = .title
            }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

            switch currentScreen {
            case .logo:
                // TODO: Draw LOGO screen here!
                DrawText("LOGO SCREEN", 20, 20, 40, .lightGray)
                DrawText("WAIT for 2 SECONDS...", 290, 220, 20, .gray)
            case .title:
                // TODO: Draw TITLE screen here!
                DrawRectangle(0, 0, screenWidth, screenHeight, .green)
                DrawText("TITLE SCREEN", 20, 20, 40, .darkGreen)
                DrawText("PRESS ENTER or TAP to JUMP to GAMEPLAY SCREEN", 120, 220, 20, .darkGreen)
            case .gameplay:
                // TODO: Draw GAMEPLAY screen here!
                DrawRectangle(0, 0, screenWidth, screenHeight, .purple)
                DrawText("GAMEPLAY SCREEN", 20, 20, 40, .maroon)
                DrawText("PRESS ENTER or TAP to JUMP to ENDING SCREEN", 130, 220, 20, .maroon)
            case .ending:
                // TODO: Draw ENDING screen here!
                DrawRectangle(0, 0, screenWidth, screenHeight, .blue)
                DrawText("ENDING SCREEN", 20, 20, 40, .darkBlue)
                DrawText("PRESS ENTER or TAP to RETURN to TITLE SCREEN", 120, 220, 20, .darkBlue)
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------

// TODO: Unload all loaded data (textures, fonts, audio) here!

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
