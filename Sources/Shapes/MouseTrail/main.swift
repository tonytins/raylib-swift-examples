/*******************************************************************************************
*
* raylib [shapes] example - Draw a mouse trail (position history)
*
* Example complexity rating: [★☆☆☆] 1/4
*
* Example originally created with raylib 5.6
*
* Example contributed by Balamurugan R (@Bala050814]) and reviewed by Ramon Santamaria (@raysan5)
*
* Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
* BSD-like license that allows static linking with closed source software
*
* Copyright (c) 2025 Balamurugan R (@Bala050814)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_mouse_trail.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Define the maximum number of positions to store in the trail
let MAX_TRAIL_LENGTH = 30

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - mouse trail")

// Array to store the history of mouse positions (our fixed-size queue)
var trailPositions = Array(repeating: Vector2(), count: MAX_TRAIL_LENGTH)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let mousePosition: Vector2 = GetMousePosition()

    // Shift all existing positions backward by one slot in the array
    // The last element (the oldest position) is dropped
    for i in stride(from: MAX_TRAIL_LENGTH - 1, to: 0, by: -1) {
        trailPositions[i] = trailPositions[i - 1]
    }

    // Store the new, current mouse position at the start of the array (Index 0)
    trailPositions[0] = mousePosition
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.black)

        // Draw the trail by looping through the history array
        for i in 0..<MAX_TRAIL_LENGTH {
            // Ensure we skip drawing if the array hasn't been fully filled on startup
            if (trailPositions[i].x != 0.0) || (trailPositions[i].y != 0.0) {
                // Calculate relative trail strength (ratio is near 1.0 for new, near 0.0 for old)
                let ratio: Float = Float(MAX_TRAIL_LENGTH - i)/Float(MAX_TRAIL_LENGTH)

                // Fade effect: oldest positions are more transparent
                // Fade (color, alpha) - alpha is 0.5 to 1.0 based on ratio
                let trailColor: Color = Fade(.skyBlue, ratio*0.5 + 0.5)

                // Size effect: oldest positions are smaller
                let trailRadius: Float = 15.0*ratio

                DrawCircleV(trailPositions[i], trailRadius, trailColor)
            }
        }

        // Draw a distinct white circle for the current mouse position (Index 0)
        DrawCircleV(mousePosition, 15.0, .white)

        DrawText("Move the mouse to see the trail effect!", 10, screenHeight - 30, 20, .lightGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
