/*******************************************************************************************
*
*   raylib [shapes] example - lines bezier
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.7, last time updated with raylib 1.7
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_lines_bezier.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shapes] example - lines bezier")

var startPoint = Vector2(x: 30, y: 30)
var endPoint = Vector2(x: Float(screenWidth) - 30, y: Float(screenHeight) - 30)
var moveStartPoint = false
var moveEndPoint = false

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let mouse: Vector2 = GetMousePosition()

    if CheckCollisionPointCircle(mouse, startPoint, 10.0) && IsMouseButtonDown(.left) { moveStartPoint = true }
    else if CheckCollisionPointCircle(mouse, endPoint, 10.0) && IsMouseButtonDown(.left) { moveEndPoint = true }

    if moveStartPoint {
        startPoint = mouse
        if IsMouseButtonReleased(.left) { moveStartPoint = false }
    }

    if moveEndPoint {
        endPoint = mouse
        if IsMouseButtonReleased(.left) { moveEndPoint = false }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("MOVE START-END POINTS WITH MOUSE", 15, 20, 20, .gray)

        // Draw line Cubic Bezier, in-out interpolation (easing), no control points
        DrawLineBezier(startPoint, endPoint, 4.0, .blue)

        // Draw start-end spline circles with some details
        DrawCircleV(startPoint, CheckCollisionPointCircle(mouse, startPoint, 10.0) ? 14.0 : 8.0, moveStartPoint ? Color.red : Color.blue)
        DrawCircleV(endPoint, CheckCollisionPointCircle(mouse, endPoint, 10.0) ? 14.0 : 8.0, moveEndPoint ? Color.red : Color.blue)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
