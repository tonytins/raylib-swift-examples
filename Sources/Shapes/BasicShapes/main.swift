/*******************************************************************************************
*
*   raylib [shapes] example - basic shapes
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.0, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_basic_shapes.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - basic shapes")

var rotation: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    rotation += 0.2
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("some basic shapes available on raylib", 20, 20, 20, .darkGray)

        // Circle shapes and lines
        DrawCircle(screenWidth/5, 120, 35, .darkBlue)
        DrawCircleGradient(Vector2(x: Float(screenWidth)/5.0, y: 220.0), 60, .green, .skyBlue)
        DrawCircleLines(screenWidth/5, 340, 80, .darkBlue)
        DrawEllipse(screenWidth/5, 120, 25, 20, .yellow)
        DrawEllipseLines(screenWidth/5, 120, 30, 25, .yellow)

        // Rectangle shapes and lines
        DrawRectangle(screenWidth/4*2 - 60, 100, 120, 60, .red)
        DrawRectangleGradientH(screenWidth/4*2 - 90, 170, 180, 130, .maroon, .gold)
        DrawRectangleLines(screenWidth/4*2 - 40, 320, 80, 60, .orange)  // NOTE: Uses QUADS internally, not lines

        // Triangle shapes and lines
        DrawTriangle(Vector2(x: Float(screenWidth)/4.0 * 3.0, y: 80.0), Vector2(x: Float(screenWidth)/4.0 * 3.0 - 60.0, y: 150.0), Vector2(x: Float(screenWidth)/4.0 * 3.0 + 60.0, y: 150.0), .violet)

        DrawTriangleLines(Vector2(x: Float(screenWidth)/4.0*3.0, y: 160.0), Vector2(x: Float(screenWidth)/4.0*3.0 - 20.0, y: 230.0), Vector2(x: Float(screenWidth)/4.0*3.0 + 20.0, y: 230.0), .darkBlue)

        // Polygon shapes and lines
        DrawPoly(Vector2(x: Float(screenWidth)/4.0*3, y: 330), 6, 80, rotation, .brown)
        DrawPolyLines(Vector2(x: Float(screenWidth)/4.0*3, y: 330), 6, 90, rotation, .brown)
        DrawPolyLinesEx(Vector2(x: Float(screenWidth)/4.0*3, y: 330), 6, 85, rotation, 6, .beige)

        // NOTE: We draw all LINES based shapes together to optimize internal drawing,
        // this way, all LINES are rendered in a single draw pass
        DrawLine(18, 42, screenWidth - 18, 42, .black)
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
