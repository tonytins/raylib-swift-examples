/*******************************************************************************************
*
*   raylib [shapes] example - following eyes
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 2.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2013-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_following_eyes.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - following eyes")

var scleraLeftPosition = Vector2(x: Float(GetScreenWidth())/2.0 - 100.0, y: Float(GetScreenHeight())/2.0)
var scleraRightPosition = Vector2(x: Float(GetScreenWidth())/2.0 + 100.0, y: Float(GetScreenHeight())/2.0)
var scleraRadius: Float = 80

var irisLeftPosition = Vector2(x: Float(GetScreenWidth())/2.0 - 100.0, y: Float(GetScreenHeight())/2.0)
var irisRightPosition = Vector2(x: Float(GetScreenWidth())/2.0 + 100.0, y: Float(GetScreenHeight())/2.0)
var irisRadius: Float = 24

var angle: Float = 0.0
var dx: Float = 0.0, dy: Float = 0.0, dxx: Float = 0.0, dyy: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    irisLeftPosition = GetMousePosition()
    irisRightPosition = GetMousePosition()

    // Check not inside the left eye sclera
    if !CheckCollisionPointCircle(irisLeftPosition, scleraLeftPosition, scleraRadius - irisRadius) {
        dx = irisLeftPosition.x - scleraLeftPosition.x
        dy = irisLeftPosition.y - scleraLeftPosition.y

        angle = atan2f(dy, dx)

        dxx = (scleraRadius - irisRadius)*cosf(angle)
        dyy = (scleraRadius - irisRadius)*sinf(angle)

        irisLeftPosition.x = scleraLeftPosition.x + dxx
        irisLeftPosition.y = scleraLeftPosition.y + dyy
    }

    // Check not inside the right eye sclera
    if !CheckCollisionPointCircle(irisRightPosition, scleraRightPosition, scleraRadius - irisRadius) {
        dx = irisRightPosition.x - scleraRightPosition.x
        dy = irisRightPosition.y - scleraRightPosition.y

        angle = atan2f(dy, dx)

        dxx = (scleraRadius - irisRadius)*cosf(angle)
        dyy = (scleraRadius - irisRadius)*sinf(angle)

        irisRightPosition.x = scleraRightPosition.x + dxx
        irisRightPosition.y = scleraRightPosition.y + dyy
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawCircleV(scleraLeftPosition, scleraRadius, .lightGray)
        DrawCircleV(irisLeftPosition, irisRadius, .brown)
        DrawCircleV(irisLeftPosition, 10, .black)

        DrawCircleV(scleraRightPosition, scleraRadius, .lightGray)
        DrawCircleV(irisRightPosition, irisRadius, .darkGreen)
        DrawCircleV(irisRightPosition, 10, .black)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
