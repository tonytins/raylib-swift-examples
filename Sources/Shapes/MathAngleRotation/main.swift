/*******************************************************************************************
*
*   raylib [shapes] example - math angle rotation
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 5.6
*
*   Example contributed by Kris (@krispy-snacc) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Kris (@krispy-snacc)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_math_angle_rotation.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 720
let screenHeight = 400

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - math angle rotation")
SetTargetFPS(60)

let center = Vector2(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0)
let lineLength: Float = 150.0

// Predefined angles for fixed lines
let angles = [0, 30, 60, 90]
let numAngles = angles.count

var totalAngle: Float = 0.0  // Animated rotation angle
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {
    // Update
    //----------------------------------------------------------------------------------
    totalAngle += 1.0  // degrees per frame
    if totalAngle >= 360.0 { totalAngle -= 360.0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.white)

        DrawText("Fixed angles + rotating line", 10, 10, 20, .lightGray)

        // Draw fixed-angle lines with colorful gradient
        for i in 0..<numAngles {
            let rad = Float(angles[i])*DEG2RAD
            let end = Vector2(x: center.x + cosf(rad)*lineLength, y: center.y + sinf(rad)*lineLength)

            // Gradient color from green → cyan → blue → magenta
            let col: Color
            switch i {
                case 0: col = .green
                case 1: col = .orange
                case 2: col = .blue
                case 3: col = .magenta
                default: col = .white
            }

            DrawLineEx(center, end, 5.0, col)

            // Draw angle label slightly offset along the line
            let textPos = Vector2(x: center.x + cosf(rad)*(lineLength + 20), y: center.y + sinf(rad)*(lineLength + 20))
            DrawText("\(angles[i])°", Int(textPos.x), Int(textPos.y), 20, col)
        }

        // Draw animated rotating line with changing color
        let animRad: Float = totalAngle*DEG2RAD
        let animEnd = Vector2(x: center.x + cosf(animRad)*lineLength, y: center.y + sinf(animRad)*lineLength)

        // Cycle through HSV colors for animated line
        let animCol: Color = ColorFromHSV(fmodf(totalAngle, 360.0), 0.8, 0.9)
        DrawLineEx(center, animEnd, 5.0, animCol)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()
//--------------------------------------------------------------------------------------
