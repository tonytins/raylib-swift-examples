/*******************************************************************************************
*
*   raylib [shapes] example - bouncing ball
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 2.5
*
*   Example contributed by Ramon Santamaria (@raysan5), reviewed by Jopestpe (@jopestpe)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2013-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_bouncing_ball.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//---------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shapes] example - bouncing ball")

var ballPosition = Vector2(x: Float(GetScreenWidth())/2.0, y: Float(GetScreenHeight())/2.0)
var ballSpeed = Vector2(x: 5.0, y: 4.0)
// An int in C; a Float here, since it's only ever compared with and drawn as one.
let ballRadius: Float = 20
var gravity: Float = 0.2

var useGravity = true
var pause = false
var framesCounter = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//----------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //-----------------------------------------------------
    if IsKeyPressed(.g) { useGravity = !useGravity }
    if IsKeyPressed(.space) { pause = !pause }

    if !pause {
        ballPosition.x += ballSpeed.x
        ballPosition.y += ballSpeed.y

        if useGravity { ballSpeed.y += gravity }

        // Check walls collision for bouncing
        if (ballPosition.x >= (Float(GetScreenWidth()) - ballRadius)) || (ballPosition.x <= ballRadius) { ballSpeed.x *= -1.0 }
        if (ballPosition.y >= (Float(GetScreenHeight()) - ballRadius)) || (ballPosition.y <= ballRadius) { ballSpeed.y *= -0.95 }
    } else { framesCounter += 1 }
    //-----------------------------------------------------

    // Draw
    //-----------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawCircleV(ballPosition, ballRadius, .maroon)
        DrawText("PRESS SPACE to PAUSE BALL MOVEMENT", 10, GetScreenHeight() - 25, 20, .lightGray)

        if useGravity { DrawText("GRAVITY: ON (Press G to disable)", 10, GetScreenHeight() - 50, 20, .darkGreen) }
        else { DrawText("GRAVITY: OFF (Press G to enable)", 10, GetScreenHeight() - 50, 20, .red) }

        // On pause, we draw a blinking message
        // C treats a nonzero int as true; Swift needs the comparison spelled out.
        if pause && (framesCounter/30)%2 != 0 { DrawText("PAUSED", 350, 200, 30, .gray) }

        DrawFPS(10, 10)

    EndDrawing()
    //-----------------------------------------------------
}

// De-Initialization
//---------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//----------------------------------------------------------
