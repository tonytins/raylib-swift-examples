/*******************************************************************************************
*
*   raylib [shapes] example - logo raylib anim
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_logo_raylib_anim.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - logo raylib anim")

var logoPositionX: Int = screenWidth/2 - 128
var logoPositionY: Int = screenHeight/2 - 128

var framesCounter = 0
var lettersCount = 0

var topSideRecWidth = 16
var leftSideRecHeight = 16

var bottomSideRecWidth = 16
var rightSideRecHeight = 16

var state = 0  // Tracking animation states (State Machine)
var alpha: Float = 1.0  // Useful for fading

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if state == 0 {  // State 0: Small box blinking
        framesCounter += 1

        if framesCounter == 120 {
            state = 1
            framesCounter = 0  // Reset counter... will be used later...
        }
    } else if state == 1 {  // State 1: Top and left bars growing
        topSideRecWidth += 4
        leftSideRecHeight += 4

        if topSideRecWidth == 256 { state = 2 }
    } else if state == 2 {  // State 2: Bottom and right bars growing
        bottomSideRecWidth += 4
        rightSideRecHeight += 4

        if bottomSideRecWidth == 256 { state = 3 }
    } else if state == 3 {  // State 3: Letters appearing (one by one)
        framesCounter += 1

        if framesCounter/12 != 0 {  // Every 12 frames, one more letter!
            lettersCount += 1
            framesCounter = 0
        }

        if lettersCount >= 10 {  // When all letters have appeared, just fade out everything
            alpha -= 0.02

            if alpha <= 0.0 {
                alpha = 0.0
                state = 4
            }
        }
    } else if state == 4 {  // State 4: Reset and Replay
        if IsKeyPressed(.r) {
            framesCounter = 0
            lettersCount = 0

            topSideRecWidth = 16
            leftSideRecHeight = 16

            bottomSideRecWidth = 16
            rightSideRecHeight = 16

            alpha = 1.0
            state = 0  // Return to State 0
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if state == 0 {
            if (framesCounter/15)%2 != 0 { DrawRectangle(logoPositionX, logoPositionY, 16, 16, .black) }
        } else if state == 1 {
            DrawRectangle(logoPositionX, logoPositionY, topSideRecWidth, 16, .black)
            DrawRectangle(logoPositionX, logoPositionY, 16, leftSideRecHeight, .black)
        } else if state == 2 {
            DrawRectangle(logoPositionX, logoPositionY, topSideRecWidth, 16, .black)
            DrawRectangle(logoPositionX, logoPositionY, 16, leftSideRecHeight, .black)

            DrawRectangle(logoPositionX + 240, logoPositionY, 16, rightSideRecHeight, .black)
            DrawRectangle(logoPositionX, logoPositionY + 240, bottomSideRecWidth, 16, .black)
        } else if state == 3 {
            DrawRectangle(logoPositionX, logoPositionY, topSideRecWidth, 16, Fade(.black, alpha))
            DrawRectangle(logoPositionX, logoPositionY + 16, 16, leftSideRecHeight - 32, Fade(.black, alpha))

            DrawRectangle(logoPositionX + 240, logoPositionY + 16, 16, rightSideRecHeight - 32, Fade(.black, alpha))
            DrawRectangle(logoPositionX, logoPositionY + 240, bottomSideRecWidth, 16, Fade(.black, alpha))

            DrawRectangle(GetScreenWidth()/2 - 112, GetScreenHeight()/2 - 112, 224, 224, Fade(.rayWhite, alpha))

            // String's prefix() in place of TextSubtext(), which returns a C pointer
            DrawText(String("raylib".prefix(lettersCount)), GetScreenWidth()/2 - 44, GetScreenHeight()/2 + 48, 50, Fade(.black, alpha))
        } else if state == 4 {
            DrawText("[R] REPLAY", 340, 200, 20, .gray)
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
