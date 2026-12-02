/*******************************************************************************************
*
*   raylib [core] example - 2d camera split screen
*
*   Example complexity rating: [★★★★] 4/4
*
*   Addapted from the core_3d_camera_split_screen example:
*       https://github.com/raysan5/raylib/blob/master/examples/core/core_3d_camera_split_screen.c
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by Gabriel dos Santos Sanches (@gabrielssanches) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 Gabriel dos Santos Sanches (@gabrielssanches)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_2d_camera_split_screen.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let PLAYER_SIZE = 40

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 440

InitWindow(screenWidth, screenHeight, "raylib [core] example - 2d camera split screen")

var player1 = Rectangle(x: 200, y: 200, width: Float(PLAYER_SIZE), height: Float(PLAYER_SIZE))
var player2 = Rectangle(x: 250, y: 200, width: Float(PLAYER_SIZE), height: Float(PLAYER_SIZE))

var camera1 = Camera2D()
camera1.target = Vector2(x: player1.x, y: player1.y)
camera1.offset = Vector2(x: 200.0, y: 200.0)
camera1.rotation = 0.0
camera1.zoom = 1.0

var camera2 = Camera2D()
camera2.target = Vector2(x: player2.x, y: player2.y)
camera2.offset = Vector2(x: 200.0, y: 200.0)
camera2.rotation = 0.0
camera2.zoom = 1.0

let screenCamera1 = LoadRenderTexture(screenWidth/2, screenHeight)
let screenCamera2 = LoadRenderTexture(screenWidth/2, screenHeight)

// Build a flipped rectangle the size of the split view to use for drawing later
var splitScreenRect = Rectangle(x: 0.0, y: 0.0, width: Float(screenCamera1.texture.width), height: Float(-screenCamera1.texture.height))

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyDown(.s) { player1.y += 3.0 }
    else if IsKeyDown(.w) { player1.y -= 3.0 }
    if IsKeyDown(.d) { player1.x += 3.0 }
    else if IsKeyDown(.a) { player1.x -= 3.0 }

    if IsKeyDown(.up) { player2.y -= 3.0 }
    else if IsKeyDown(.down) { player2.y += 3.0 }
    if IsKeyDown(.right) { player2.x += 3.0 }
    else if IsKeyDown(.left) { player2.x -= 3.0 }

    camera1.target = Vector2(x: player1.x, y: player1.y)
    camera2.target = Vector2(x: player2.x, y: player2.y)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginTextureMode(screenCamera1)
        ClearBackground(.rayWhite)

        BeginMode2D(camera1)

            // Draw full scene with first camera
            for i in 0..<screenWidth/PLAYER_SIZE + 1 {
                DrawLineV(Vector2(x: Float(PLAYER_SIZE*i), y: 0), Vector2(x: Float(PLAYER_SIZE*i), y: Float(screenHeight)), .lightGray)
            }

            for i in 0..<screenHeight/PLAYER_SIZE + 1 {
                DrawLineV(Vector2(x: 0, y: Float(PLAYER_SIZE*i)), Vector2(x: Float(screenWidth), y: Float(PLAYER_SIZE*i)), .lightGray)
            }

            for i in 0..<screenWidth/PLAYER_SIZE {
                for j in 0..<screenHeight/PLAYER_SIZE {
                    DrawText("[\(i),\(j)]", 10 + PLAYER_SIZE*i, 15 + PLAYER_SIZE*j, 10, .lightGray)
                }
            }

            DrawRectangleRec(player1, .red)
            DrawRectangleRec(player2, .blue)
        EndMode2D()

        DrawRectangle(0, 0, GetScreenWidth()/2, 30, Fade(.rayWhite, 0.6))
        DrawText("PLAYER1: W/S/A/D to move", 10, 10, 10, .maroon)

    EndTextureMode()

    BeginTextureMode(screenCamera2)
        ClearBackground(.rayWhite)

        BeginMode2D(camera2)

            // Draw full scene with second camera
            for i in 0..<screenWidth/PLAYER_SIZE + 1 {
                DrawLineV(Vector2(x: Float(PLAYER_SIZE*i), y: 0), Vector2(x: Float(PLAYER_SIZE*i), y: Float(screenHeight)), .lightGray)
            }

            for i in 0..<screenHeight/PLAYER_SIZE + 1 {
                DrawLineV(Vector2(x: 0, y: Float(PLAYER_SIZE*i)), Vector2(x: Float(screenWidth), y: Float(PLAYER_SIZE*i)), .lightGray)
            }

            for i in 0..<screenWidth/PLAYER_SIZE {
                for j in 0..<screenHeight/PLAYER_SIZE {
                    DrawText("[\(i),\(j)]", 10 + PLAYER_SIZE*i, 15 + PLAYER_SIZE*j, 10, .lightGray)
                }
            }

            DrawRectangleRec(player1, .red)
            DrawRectangleRec(player2, .blue)

        EndMode2D()

        DrawRectangle(0, 0, GetScreenWidth()/2, 30, Fade(.rayWhite, 0.6))
        DrawText("PLAYER2: UP/DOWN/LEFT/RIGHT to move", 10, 10, 10, .darkBlue)

    EndTextureMode()

    // Draw both views render textures to the screen side by side
    BeginDrawing()
        ClearBackground(.black)

        DrawTextureRec(screenCamera1.texture, splitScreenRect, Vector2(x: 0, y: 0), .white)
        DrawTextureRec(screenCamera2.texture, splitScreenRect, Vector2(x: Float(screenWidth)/2.0, y: 0), .white)

        DrawRectangle(GetScreenWidth()/2 - 2, 0, 4, GetScreenHeight(), .lightGray)
    EndDrawing()
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(screenCamera1)  // Unload render texture
UnloadRenderTexture(screenCamera2)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
