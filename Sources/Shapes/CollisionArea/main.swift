/*******************************************************************************************
*
*   raylib [shapes] example - collision area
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
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_collision_area.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//---------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - collision area")

// Box A: Moving box
var boxA = Rectangle(x: 10, y: Float(GetScreenHeight())/2.0 - 50, width: 200, height: 100)
// An int in C, added to a float field; a Float here so the addition needs no conversion.
var boxASpeedX: Float = 4

// Box B: Mouse moved box
var boxB = Rectangle(x: Float(GetScreenWidth())/2.0 - 30, y: Float(GetScreenHeight())/2.0 - 30, width: 60, height: 60)

var boxCollision = Rectangle()  // Collision rectangle

let screenUpperLimit = 40  // Top menu limits

var pause = false  // Movement pause
var collision = false  // Collision detection

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//----------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //-----------------------------------------------------
    // Move box if not paused
    if !pause { boxA.x += boxASpeedX }

    // Bounce box on x screen limits
    if ((boxA.x + boxA.width) >= Float(GetScreenWidth())) || (boxA.x <= 0) { boxASpeedX *= -1 }

    // Update player-controlled-box (box02)
    boxB.x = Float(GetMouseX()) - boxB.width/2
    boxB.y = Float(GetMouseY()) - boxB.height/2

    // Make sure Box B does not go out of move area limits
    if (boxB.x + boxB.width) >= Float(GetScreenWidth()) { boxB.x = Float(GetScreenWidth()) - boxB.width }
    else if boxB.x <= 0 { boxB.x = 0 }

    if (boxB.y + boxB.height) >= Float(GetScreenHeight()) { boxB.y = Float(GetScreenHeight()) - boxB.height }
    else if boxB.y <= Float(screenUpperLimit) { boxB.y = Float(screenUpperLimit) }

    // Check boxes collision
    collision = CheckCollisionRecs(boxA, boxB)

    // Get collision rectangle (only on collision)
    if collision { boxCollision = GetCollisionRec(boxA, boxB) }

    // Pause Box A movement
    if IsKeyPressed(.space) { pause = !pause }
    //-----------------------------------------------------

    // Draw
    //-----------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawRectangle(0, 0, screenWidth, screenUpperLimit, collision ? Color.red : Color.black)

        DrawRectangleRec(boxA, .gold)
        DrawRectangleRec(boxB, .blue)

        if collision {
            // Draw collision area
            DrawRectangleRec(boxCollision, .lime)

            // Draw collision message
            // GetScreenWidth() returns Int32 while MeasureText returns Int; every int argument
            // in one call must share a type, so convert with Int().
            DrawText("COLLISION!", Int(GetScreenWidth())/2 - MeasureText("COLLISION!", 20)/2, screenUpperLimit/2 - 10, 20, .black)

            // Draw collision area
            DrawText("Collision Area: \(Int(boxCollision.width)*Int(boxCollision.height))", Int(GetScreenWidth())/2 - 100, screenUpperLimit + 10, 20, .black)
        }

        // Draw help instructions
        DrawText("Press SPACE to PAUSE/RESUME", 20, screenHeight - 35, 20, .lightGray)

        DrawFPS(10, 10)

    EndDrawing()
    //-----------------------------------------------------
}

// De-Initialization
//---------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//----------------------------------------------------------
