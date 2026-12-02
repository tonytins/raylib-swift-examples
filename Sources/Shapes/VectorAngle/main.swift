/*******************************************************************************************
*
*   raylib [shapes] example - vector angle
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.0, last time updated with raylib 5.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_vector_angle.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800

let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - vector angle")

var v0 = Vector2(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0)
var v1: Vector2 = Vector2Add(v0, Vector2(x: 100.0, y: 80.0))
var v2 = Vector2()  // Updated with mouse position

var angle: Float = 0.0  // Angle in degrees
var angleMode = 0  // 0-Vector2Angle(), 1-Vector2LineAngle()

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    var startangle: Float = 0.0

    if angleMode == 0 { startangle = -Vector2LineAngle(v0, v1)*RAD2DEG }
    if angleMode == 1 { startangle = 0.0 }

    v2 = GetMousePosition()

    if IsKeyPressed(.space) { angleMode = angleMode == 0 ? 1 : 0 }  // C flips the int with !

    if (angleMode == 0) && IsMouseButtonDown(.right) { v1 = GetMousePosition() }

    if angleMode == 0 {
        // Calculate angle between two vectors, considering a common origin (v0)
        let v1Normal: Vector2 = Vector2Normalize(Vector2Subtract(v1, v0))
        let v2Normal: Vector2 = Vector2Normalize(Vector2Subtract(v2, v0))

        angle = Vector2Angle(v1Normal, v2Normal)*RAD2DEG
    } else if angleMode == 1 {
        // Calculate angle defined by a two vectors line, in reference to horizontal line
        angle = Vector2LineAngle(v0, v2)*RAD2DEG
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if angleMode == 0 {
            DrawText("MODE 0: Angle between V1 and V2", 10, 10, 20, .black)
            DrawText("Right Click to Move V2", 10, 30, 20, .darkGray)

            DrawLineEx(v0, v1, 2.0, .black)
            DrawLineEx(v0, v2, 2.0, .red)

            DrawCircleSector(v0, 40.0, startangle, startangle + angle, 32, Fade(.green, 0.6))
        } else if angleMode == 1 {
            DrawText("MODE 1: Angle formed by line V1 to V2", 10, 10, 20, .black)

            DrawLine(0, screenHeight/2, screenWidth, screenHeight/2, .lightGray)
            DrawLineEx(v0, v2, 2.0, .red)

            DrawCircleSector(v0, 40.0, startangle, startangle - angle, 32, Fade(.green, 0.6))
        }

        DrawText("v0", Int(v0.x), Int(v0.y), 10, .darkGray)

        // If the line from v0 to v1 would overlap the text, move it's position up 10
        if angleMode == 0 && Vector2Subtract(v0, v1).y > 0.0 { DrawText("v1", Int(v1.x), Int(v1.y)-10, 10, .darkGray) }
        if angleMode == 0 && Vector2Subtract(v0, v1).y < 0.0 { DrawText("v1", Int(v1.x), Int(v1.y), 10, .darkGray) }

        // If angle mode 1, use v1 to emphasize the horizontal line
        if angleMode == 1 { DrawText("v1", Int(v0.x) + 40, Int(v0.y), 10, .darkGray) }

        // position adjusted by -10 so it isn't hidden by cursor
        DrawText("v2", Int(v2.x)-10, Int(v2.y)-10, 10, .darkGray)

        DrawText("Press SPACE to change MODE", 460, 10, 20, .darkGray)
        DrawText(TextFormat("ANGLE: %2.2f", angle), 10, 70, 20, .lime)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
