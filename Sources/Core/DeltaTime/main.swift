/*******************************************************************************************
*
*   raylib [core] example - delta time
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 6.0
*
*   Example contributed by Robin (@RobinsAviary) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Robin (@RobinsAviary)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_delta_time.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

// Foundation for String(format:), which stands in for raylib's TextFormat.
import Foundation
import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - delta time")

var currentFps = 60

// Store the position for the both of the circles
var deltaCircle = Vector2(x: 0, y: Float(screenHeight)/3.0)
var frameCircle = Vector2(x: 0, y: Float(screenHeight)*(2.0/3.0))

// The speed applied to both circles
let speed: Float = 10.0
let circleRadius: Float = 32.0

SetTargetFPS(currentFps)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Adjust the FPS target based on the mouse wheel
    let mouseWheel = GetMouseWheelMove()
    if mouseWheel != 0 {
        currentFps += Int(mouseWheel)
        if currentFps < 0 { currentFps = 0 }
        SetTargetFPS(currentFps)
    }

    // GetFrameTime() returns the time it took to draw the last frame, in seconds (usually called delta time)
    // Uses the delta time to make the circle look like it's moving at a "consistent" speed regardless of FPS

    // Multiply by 6.0 (an arbitrary value) in order to make the speed
    // visually closer to the other circle (at 60 fps), for comparison
    deltaCircle.x += GetFrameTime()*6.0*speed
    // This circle can move faster or slower visually depending on the FPS
    frameCircle.x += 0.1*speed

    // If either circle is off the screen, reset it back to the start
    // Swift doesn't convert Int to Float on its own, so the comparison converts explicitly.
    if deltaCircle.x > Float(screenWidth) { deltaCircle.x = 0 }
    if frameCircle.x > Float(screenWidth) { frameCircle.x = 0 }

    // Reset both circles positions
    if IsKeyPressed(.r) {
        deltaCircle.x = 0
        frameCircle.x = 0
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.rayWhite)

        // Draw both circles to the screen
        DrawCircleV(deltaCircle, circleRadius, .red)
        DrawCircleV(frameCircle, circleRadius, .blue)

        // Draw the help text
        // Determine what help text to show depending on the current FPS target
        // TextFormat is a C variadic function, which Swift can't call; string
        // interpolation covers plain %i. Swift checks that fpsText is set before use.
        let fpsText: String
        if currentFps <= 0 { fpsText = "FPS: unlimited (\(GetFPS()))" }
        else { fpsText = "FPS: \(GetFPS()) (target: \(currentFps))" }
        DrawText(fpsText, 10, 10, 20, .darkGray)
        // String(format:) keeps printf's formatting for anything interpolation can't do.
        DrawText(String(format: "Frame time: %02.02f ms", GetFrameTime()), 10, 30, 20, .darkGray)
        DrawText("Use the scroll wheel to change the fps limit, r to reset", 10, 50, 20, .darkGray)

        // Draw the text above the circles
        DrawText("FUNC: x += GetFrameTime()*speed", 10, 90, 20, .red)
        DrawText("FUNC: x += speed", 10, 240, 20, .blue)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
