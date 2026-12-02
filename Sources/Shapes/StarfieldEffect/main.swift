/*******************************************************************************************
*
*   raylib [shapes] example - starfield effect
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 6.0
*
*   Example contributed by JP Mortiboys (@themushroompirates) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 JP Mortiboys (@themushroompirates)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_starfield_effect.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let STAR_COUNT = 420

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - starfield effect")

let bgColor = ColorLerp(.darkBlue, .black, 0.69)

// Speed at which we fly forward
var speed: Float = 10.0/9.0

// We're either drawing lines or circles
var drawLines = true

var stars = Array(repeating: Vector3(), count: STAR_COUNT)
var starsScreenPos = Array(repeating: Vector2(), count: STAR_COUNT)

// Setup the stars with a random position
for i in 0..<STAR_COUNT {
    stars[i].x = Float(GetRandomValue(-screenWidth/2, screenWidth/2))
    stars[i].y = Float(GetRandomValue(-screenHeight/2, screenHeight/2))
    stars[i].z = 1.0
}

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Change speed based on mouse
    let mouseMove: Float = GetMouseWheelMove()
    if Int(mouseMove) != 0 { speed += 2.0*mouseMove/9.0 }
    if speed < 0.0 { speed = 0.1 }
    else if speed > 2.0 { speed = 2.0 }

    // Toggle lines / points with space bar
    if IsKeyPressed(.space) { drawLines = !drawLines }

    let dt: Float = GetFrameTime()
    for i in 0..<STAR_COUNT {
        // Update star's timer
        stars[i].z -= dt*speed

        // Calculate the screen position
        starsScreenPos[i] = Vector2(x: Float(screenWidth)*0.5 + stars[i].x/stars[i].z, y: Float(screenHeight)*0.5 + stars[i].y/stars[i].z)

        // If the star is too old, or offscreen, it dies and we make a new random one
        if (stars[i].z < 0.0) || (starsScreenPos[i].x < 0) || (starsScreenPos[i].y < 0.0) || (starsScreenPos[i].x > Float(screenWidth)) || (starsScreenPos[i].y > Float(screenHeight)) {
            stars[i].x = Float(GetRandomValue(-screenWidth/2, screenWidth/2))
            stars[i].y = Float(GetRandomValue(-screenHeight/2, screenHeight/2))
            stars[i].z = 1.0
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(bgColor)

        for i in 0..<STAR_COUNT {
            if drawLines {
                // Get the time a little while ago for this star, but clamp it
                let t: Float = Clamp(stars[i].z + 1.0/32.0, 0.0, 1.0)

                // If it's different enough from the current time, we proceed
                if (t - stars[i].z) > 1e-3 {
                    // Calculate the screen position of the old point
                    let startPos: Vector2 = Vector2(x: Float(screenWidth)*0.5 + stars[i].x/t, y: Float(screenHeight)*0.5 + stars[i].y/t)

                    // Draw a line connecting the old point to the current point
                    DrawLineV(startPos, starsScreenPos[i], .rayWhite)
                }
            } else {
                // Make the radius grow as the star ages
                let radius: Float = Lerp(stars[i].z, 1.0, 5.0)

                // Draw the circle
                DrawCircleV(starsScreenPos[i], radius, .rayWhite)
            }
        }

        DrawText(TextFormat("[MOUSE WHEEL] Current Speed: %.0f", 9.0*speed/2.0), 10, 40, 20, .rayWhite)
        DrawText("[SPACE] Current draw mode: \(drawLines ? "Lines" : "Circles")", 10, 70, 20, .rayWhite)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
