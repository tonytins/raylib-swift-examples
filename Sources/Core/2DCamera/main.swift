/*******************************************************************************************
*
*   raylib [core] example - 2d camera
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.5, last time updated with raylib 3.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2016-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_2d_camera.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_BUILDINGS = 100

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - 2d camera")

var player = Rectangle(x: 400, y: 280, width: 40, height: 40)
// C's fixed-size arrays become Swift arrays, filled in the loop below.
var buildings = Array(repeating: Rectangle(), count: MAX_BUILDINGS)
var buildColors = Array(repeating: Color(), count: MAX_BUILDINGS)

var spacing = 0

for i in 0..<MAX_BUILDINGS {
    buildings[i].width = Float(GetRandomValue(50, 200))
    buildings[i].height = Float(GetRandomValue(100, 800))
    // Swift never converts Int to Float on its own, as C does here.
    buildings[i].y = Float(screenHeight) - 130.0 - buildings[i].height
    buildings[i].x = -6000.0 + Float(spacing)

    spacing += Int(buildings[i].width)

    buildColors[i] = Color(r: UInt8(GetRandomValue(200, 240)), g: UInt8(GetRandomValue(200, 240)), b: UInt8(GetRandomValue(200, 250)), a: 255)
}

var camera = Camera2D()
camera.target = Vector2(x: player.x + 20.0, y: player.y + 20.0)
camera.offset = Vector2(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0)
camera.rotation = 0.0
camera.zoom = 1.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Player movement
    if IsKeyDown(.right) { player.x += 2 }
    else if IsKeyDown(.left) { player.x -= 2 }

    // Camera target follows player
    camera.target = Vector2(x: player.x + 20, y: player.y + 20)

    // Camera rotation controls
    if IsKeyDown(.a) { camera.rotation -= 1 }
    else if IsKeyDown(.s) { camera.rotation += 1 }

    // Limit camera rotation to 80 degrees (-40 to 40)
    if camera.rotation > 40 { camera.rotation = 40 }
    else if camera.rotation < -40 { camera.rotation = -40 }

    // Camera zoom controls
    // Uses log scaling to provide consistent zoom speed
    camera.zoom = expf(logf(camera.zoom) + (Float(GetMouseWheelMove())*0.1))

    if camera.zoom > 3.0 { camera.zoom = 3.0 }
    else if camera.zoom < 0.1 { camera.zoom = 0.1 }

    // Camera reset (zoom and rotation)
    if IsKeyPressed(.r) {
        camera.zoom = 1.0
        camera.rotation = 0.0
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode2D(camera)

            DrawRectangle(-6000, 320, 13000, 8000, .darkGray)

            for i in 0..<MAX_BUILDINGS { DrawRectangleRec(buildings[i], buildColors[i]) }

            DrawRectangleRec(player, .red)

            DrawLine(Int(camera.target.x), -screenHeight*10, Int(camera.target.x), screenHeight*10, .green)
            DrawLine(-screenWidth*10, Int(camera.target.y), screenWidth*10, Int(camera.target.y), .green)

        EndMode2D()

        DrawText("SCREEN AREA", 640, 10, 20, .red)

        DrawRectangle(0, 0, screenWidth, 5, .red)
        DrawRectangle(0, 5, 5, screenHeight - 10, .red)
        DrawRectangle(screenWidth - 5, 5, 5, screenHeight - 10, .red)
        DrawRectangle(0, screenHeight - 5, screenWidth, 5, .red)

        DrawRectangle( 10, 10, 250, 113, Fade(.skyBlue, 0.5))
        DrawRectangleLines( 10, 10, 250, 113, .blue)

        DrawText("Free 2D camera controls:", 20, 20, 10, .black)
        DrawText("- Right/Left to move player", 40, 40, 10, .darkGray)
        DrawText("- Mouse Wheel to Zoom in-out", 40, 60, 10, .darkGray)
        DrawText("- A / S to Rotate", 40, 80, 10, .darkGray)
        DrawText("- R to reset Zoom and Rotation", 40, 100, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
