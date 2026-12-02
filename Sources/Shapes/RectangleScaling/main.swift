/*******************************************************************************************
*
*   raylib [shapes] example - rectangle scaling
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 2.5
*
*   Example contributed by Vlad Adrian (@demizdor) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2018-2025 Vlad Adrian (@demizdor) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_rectangle_scaling.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MOUSE_SCALE_MARK_SIZE: Float = 12  // Only used with Rectangle fields, which are Floats

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - rectangle scaling")

var rec = Rectangle(x: 100, y: 100, width: 200, height: 80)

var mousePosition = Vector2()

var mouseScaleReady = false
var mouseScaleMode = false

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    mousePosition = GetMousePosition()

    if CheckCollisionPointRec(mousePosition, Rectangle(x: rec.x + rec.width - MOUSE_SCALE_MARK_SIZE, y: rec.y + rec.height - MOUSE_SCALE_MARK_SIZE, width: MOUSE_SCALE_MARK_SIZE, height: MOUSE_SCALE_MARK_SIZE)) {
        mouseScaleReady = true
        if IsMouseButtonPressed(.left) { mouseScaleMode = true }
    } else { mouseScaleReady = false }

    if mouseScaleMode {
        mouseScaleReady = true

        rec.width = (mousePosition.x - rec.x)
        rec.height = (mousePosition.y - rec.y)

        // Check minimum rec size
        if rec.width < MOUSE_SCALE_MARK_SIZE { rec.width = MOUSE_SCALE_MARK_SIZE }
        if rec.height < MOUSE_SCALE_MARK_SIZE { rec.height = MOUSE_SCALE_MARK_SIZE }

        // Check maximum rec size
        if rec.width > (Float(GetScreenWidth()) - rec.x) { rec.width = Float(GetScreenWidth()) - rec.x }
        if rec.height > (Float(GetScreenHeight()) - rec.y) { rec.height = Float(GetScreenHeight()) - rec.y }

        if IsMouseButtonReleased(.left) { mouseScaleMode = false }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("Scale rectangle dragging from bottom-right corner!", 10, 10, 20, .gray)

        DrawRectangleRec(rec, Fade(.green, 0.5))

        if mouseScaleReady {
            DrawRectangleLinesEx(rec, 1, .red)
            DrawTriangle(Vector2(x: rec.x + rec.width - MOUSE_SCALE_MARK_SIZE, y: rec.y + rec.height), Vector2(x: rec.x + rec.width, y: rec.y + rec.height), Vector2(x: rec.x + rec.width, y: rec.y + rec.height - MOUSE_SCALE_MARK_SIZE), .red)
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
