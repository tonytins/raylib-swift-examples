/*******************************************************************************************
*
*   raylib [core] example - window flags
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 3.5, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2020-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_window_flags.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//---------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

// Possible window flags
    /*
    FLAG_VSYNC_HINT
    FLAG_FULLSCREEN_MODE    -> not working properly -> wrong scaling!
    FLAG_WINDOW_RESIZABLE
    FLAG_WINDOW_UNDECORATED
    FLAG_WINDOW_TRANSPARENT
    FLAG_WINDOW_HIDDEN
    FLAG_WINDOW_MINIMIZED   -> Not supported on window creation
    FLAG_WINDOW_MAXIMIZED   -> Not supported on window creation
    FLAG_WINDOW_UNFOCUSED
    FLAG_WINDOW_TOPMOST
    FLAG_WINDOW_HIGHDPI     -> errors after minimize-resize, fb size is recalculated
    FLAG_WINDOW_ALWAYS_RUN
    FLAG_MSAA_4X_HINT
    */

// Set configuration flags for window creation
//SetConfigFlags(FLAG_VSYNC_HINT | FLAG_MSAA_4X_HINT | FLAG_WINDOW_HIGHDPI);// | FLAG_WINDOW_TRANSPARENT);
InitWindow(screenWidth, screenHeight, "raylib [core] example - window flags")

var ballPosition = Vector2(x: Float(GetScreenWidth())/2.0, y: Float(GetScreenHeight())/2.0)
var ballSpeed = Vector2(x: 5.0, y: 4.0)
var ballRadius: Float = 20

var framesCounter = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//----------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //-----------------------------------------------------
    if IsKeyPressed(.f) { ToggleFullscreen() }  // modifies window size when scaling!

    if IsKeyPressed(.r) {
        if IsWindowState(.windowResizable) { ClearWindowState(.windowResizable) }
        else { SetWindowState(.windowResizable) }
    }

    if IsKeyPressed(.d) {
        if IsWindowState(.windowUndecorated) { ClearWindowState(.windowUndecorated) }
        else { SetWindowState(.windowUndecorated) }
    }

    if IsKeyPressed(.h) {
        if !IsWindowState(.windowHidden) { SetWindowState(.windowHidden) }

        framesCounter = 0
    }

    if IsWindowState(.windowHidden) {
        framesCounter += 1
        if framesCounter >= 240 { ClearWindowState(.windowHidden) }  // Show window after 3 seconds
    }

    if IsKeyPressed(.n) {
        if !IsWindowState(.windowMinimized) { MinimizeWindow() }

        framesCounter = 0
    }

    if IsWindowState(.windowMinimized) {
        framesCounter += 1
        if framesCounter >= 240 {
            RestoreWindow()  // Restore window after 3 seconds
            framesCounter = 0
        }
    }

    if IsKeyPressed(.m) {
        // NOTE: Requires FLAG_WINDOW_RESIZABLE enabled!
        if IsWindowState(.windowMaximized) { RestoreWindow() }
        else { MaximizeWindow() }
    }

    if IsKeyPressed(.u) {
        if IsWindowState(.windowUnfocused) { ClearWindowState(.windowUnfocused) }
        else { SetWindowState(.windowUnfocused) }
    }

    if IsKeyPressed(.t) {
        if IsWindowState(.windowTopmost) { ClearWindowState(.windowTopmost) }
        else { SetWindowState(.windowTopmost) }
    }

    if IsKeyPressed(.a) {
        if IsWindowState(.windowAlwaysRun) { ClearWindowState(.windowAlwaysRun) }
        else { SetWindowState(.windowAlwaysRun) }
    }

    if IsKeyPressed(.v) {
        if IsWindowState(.vsyncHint) { ClearWindowState(.vsyncHint) }
        else { SetWindowState(.vsyncHint) }
    }

    if IsKeyPressed(.b) { ToggleBorderlessWindowed() }

    // Bouncing ball logic
    ballPosition.x += ballSpeed.x
    ballPosition.y += ballSpeed.y
    if (ballPosition.x >= (Float(GetScreenWidth()) - ballRadius)) || (ballPosition.x <= ballRadius) { ballSpeed.x *= -1.0 }
    if (ballPosition.y >= (Float(GetScreenHeight()) - ballRadius)) || (ballPosition.y <= ballRadius) { ballSpeed.y *= -1.0 }
    //-----------------------------------------------------

    // Draw
    //-----------------------------------------------------
    BeginDrawing()

    if IsWindowState(.windowTransparent) { ClearBackground(.blank) }
    else { ClearBackground(.rayWhite) }

    DrawCircleV(ballPosition, ballRadius, .maroon)
    DrawRectangleLinesEx(Rectangle(x: 0, y: 0, width: Float(GetScreenWidth()), height: Float(GetScreenHeight())), 4, .rayWhite)

    DrawCircleV(GetMousePosition(), 10, .darkBlue)

    DrawFPS(10, 10)

    DrawText("Screen Size: [\(GetScreenWidth()), \(GetScreenHeight())]", 10, 40, 10, .green)

    // Draw window state info
    DrawText("Following flags can be set after window creation:", 10, 60, 10, .gray)
    if IsWindowState(.fullscreenMode) { DrawText("[F] FLAG_FULLSCREEN_MODE: on", 10, 80, 10, .lime) }
    else { DrawText("[F] FLAG_FULLSCREEN_MODE: off", 10, 80, 10, .maroon) }
    if IsWindowState(.windowResizable) { DrawText("[R] FLAG_WINDOW_RESIZABLE: on", 10, 100, 10, .lime) }
    else { DrawText("[R] FLAG_WINDOW_RESIZABLE: off", 10, 100, 10, .maroon) }
    if IsWindowState(.windowUndecorated) { DrawText("[D] FLAG_WINDOW_UNDECORATED: on", 10, 120, 10, .lime) }
    else { DrawText("[D] FLAG_WINDOW_UNDECORATED: off", 10, 120, 10, .maroon) }
    if IsWindowState(.windowHidden) { DrawText("[H] FLAG_WINDOW_HIDDEN: on", 10, 140, 10, .lime) }
    else { DrawText("[H] FLAG_WINDOW_HIDDEN: off (hides for 3 seconds)", 10, 140, 10, .maroon) }
    if IsWindowState(.windowMinimized) { DrawText("[N] FLAG_WINDOW_MINIMIZED: on", 10, 160, 10, .lime) }
    else { DrawText("[N] FLAG_WINDOW_MINIMIZED: off (restores after 3 seconds)", 10, 160, 10, .maroon) }
    if IsWindowState(.windowMaximized) { DrawText("[M] FLAG_WINDOW_MAXIMIZED: on", 10, 180, 10, .lime) }
    else { DrawText("[M] FLAG_WINDOW_MAXIMIZED: off", 10, 180, 10, .maroon) }
    if IsWindowState(.windowUnfocused) { DrawText("[G] FLAG_WINDOW_UNFOCUSED: on", 10, 200, 10, .lime) }
    else { DrawText("[U] FLAG_WINDOW_UNFOCUSED: off", 10, 200, 10, .maroon) }
    if IsWindowState(.windowTopmost) { DrawText("[T] FLAG_WINDOW_TOPMOST: on", 10, 220, 10, .lime) }
    else { DrawText("[T] FLAG_WINDOW_TOPMOST: off", 10, 220, 10, .maroon) }
    if IsWindowState(.windowAlwaysRun) { DrawText("[A] FLAG_WINDOW_ALWAYS_RUN: on", 10, 240, 10, .lime) }
    else { DrawText("[A] FLAG_WINDOW_ALWAYS_RUN: off", 10, 240, 10, .maroon) }
    if IsWindowState(.vsyncHint) { DrawText("[V] FLAG_VSYNC_HINT: on", 10, 260, 10, .lime) }
    else { DrawText("[V] FLAG_VSYNC_HINT: off", 10, 260, 10, .maroon) }
    if IsWindowState(.borderlessWindowedMode) { DrawText("[B] FLAG_BORDERLESS_WINDOWED_MODE: on", 10, 280, 10, .lime) }
    else { DrawText("[B] FLAG_BORDERLESS_WINDOWED_MODE: off", 10, 280, 10, .maroon) }

    DrawText("Following flags can only be set before window creation:", 10, 320, 10, .gray)
    if IsWindowState(.windowHighdpi) { DrawText("FLAG_WINDOW_HIGHDPI: on", 10, 340, 10, .lime) }
    else { DrawText("FLAG_WINDOW_HIGHDPI: off", 10, 340, 10, .maroon) }
    if IsWindowState(.windowTransparent) { DrawText("FLAG_WINDOW_TRANSPARENT: on", 10, 360, 10, .lime) }
    else { DrawText("FLAG_WINDOW_TRANSPARENT: off", 10, 360, 10, .maroon) }
    if IsWindowState(.msaa4xHint) { DrawText("FLAG_MSAA_4X_HINT: on", 10, 380, 10, .lime) }
    else { DrawText("FLAG_MSAA_4X_HINT: off", 10, 380, 10, .maroon) }

    EndDrawing()
    //-----------------------------------------------------
}

// De-Initialization
//---------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//----------------------------------------------------------
