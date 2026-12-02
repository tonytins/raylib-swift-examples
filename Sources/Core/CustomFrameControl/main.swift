/*******************************************************************************************
*
*   raylib [core] example - custom frame control
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: WARNING: This is an example for advanced users willing to have full control over
*   the frame processes. By default, EndDrawing() calls the following processes:
*       1. Draw remaining batch data: rlDrawRenderBatchActive()
*       2. SwapScreenBuffer()
*       3. Frame time control: WaitTime()
*       4. PollInputEvents()
*
*   To avoid steps 2, 3 and 4, flag SUPPORT_CUSTOM_FRAME_CONTROL can be enabled in
*   config.h (it requires recompiling raylib). This way those steps are up to the user
*
*   Note that enabling this flag invalidates some functions:
*       - GetFrameTime()
*       - SetTargetFPS()
*       - GetFPS()
*
*   Example originally created with raylib 4.0, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_custom_frame_control.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - custom frame control")

// Custom timming variables
var previousTime = GetTime()  // Previous time measure
var currentTime: Double = 0.0  // Current time measure
var updateDrawTime: Double = 0.0  // Update + Draw time
var waitTime: Double = 0.0  // Wait time (if target fps required)
var deltaTime: Float = 0.0  // Frame time (Update + Draw + Wait time)

var timeCounter: Float = 0.0  // Accumulative time counter (seconds)
var position: Float = 0.0  // Circle position
var pause = false  // Pause control flag

var targetFPS = 60  // Our initial target fps
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // NOTE: On non web platforms the PollInputEvents just works before the inputs checks.
    // raylib-swift doesn't build for the web, so the web-only call after the input checks is left out.
    PollInputEvents()  // Poll input events (SUPPORT_CUSTOM_FRAME_CONTROL)

    if IsKeyPressed(.space) { pause = !pause }

    if IsKeyPressed(.up) { targetFPS += 20 }
    else if IsKeyPressed(.down) { targetFPS -= 20 }

    if targetFPS < 0 { targetFPS = 0 }

    if !pause {
        position += 200*deltaTime  // We move at 200 pixels per second
        if position >= Float(GetScreenWidth()) { position = 0 }
        timeCounter += deltaTime  // We count time (seconds)
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        for i in 0..<Int(GetScreenWidth())/200 { DrawRectangle(200*i, 0, 1, Int(GetScreenHeight()), .skyBlue) }

        DrawCircle(Int(position), Int(GetScreenHeight())/2 - 25, 50, .red)

        DrawText(TextFormat("%03.0f ms", timeCounter*1000.0), Int(position) - 40, Int(GetScreenHeight())/2 - 100, 20, .maroon)
        DrawText(TextFormat("PosX: %03.0f", position), Int(position) - 50, Int(GetScreenHeight())/2 + 40, 20, .black)

        DrawText("Circle is moving at a constant 200 pixels/sec,\nindependently of the frame rate.", 10, 10, 20, .darkGray)
        DrawText("PRESS SPACE to PAUSE MOVEMENT", 10, GetScreenHeight() - 60, 20, .gray)
        DrawText("PRESS UP | DOWN to CHANGE TARGET FPS", 10, GetScreenHeight() - 30, 20, .gray)
        DrawText("TARGET FPS: \(targetFPS)", GetScreenWidth() - 220, 10, 20, .lime)
        if deltaTime != 0 {
            DrawText("CURRENT FPS: \(Int(1.0/deltaTime))", GetScreenWidth() - 220, 40, 20, .green)
        }

    EndDrawing()

    // NOTE: In case raylib is configured to SUPPORT_CUSTOM_FRAME_CONTROL,
    // Events polling, screen buffer swap and frame time control must be managed by the user

    SwapScreenBuffer()  // Flip the back buffer to screen (front buffer)

    currentTime = GetTime()
    updateDrawTime = currentTime - previousTime

    if targetFPS > 0 {  // We want a fixed frame rate
        waitTime = (1.0/Double(targetFPS)) - updateDrawTime
        if waitTime > 0.0 {
            WaitTime(waitTime)
            currentTime = GetTime()
            deltaTime = Float(currentTime - previousTime)
        }
    } else { deltaTime = Float(updateDrawTime) }  // Framerate could be variable

    previousTime = currentTime
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
