/*******************************************************************************************
*
*   raylib [core] example - 3d camera split screen
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 3.7, last time updated with raylib 4.0
*
*   Example contributed by Jeffery Myers (@JeffM2501) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Jeffery Myers (@JeffM2501)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_3d_camera_split_screen.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - 3d camera split screen")

// Setup player 1 camera and screen
var cameraPlayer1 = Camera()
cameraPlayer1.fovy = 45.0
cameraPlayer1.up.y = 1.0
cameraPlayer1.target.y = 1.0
cameraPlayer1.position.z = -3.0
cameraPlayer1.position.y = 1.0

let screenPlayer1 = LoadRenderTexture(screenWidth/2, screenHeight)

// Setup player two camera and screen
var cameraPlayer2 = Camera()
cameraPlayer2.fovy = 45.0
cameraPlayer2.up.y = 1.0
cameraPlayer2.target.y = 3.0
cameraPlayer2.position.x = -3.0
cameraPlayer2.position.y = 3.0

let screenPlayer2 = LoadRenderTexture(screenWidth/2, screenHeight)

// Build a flipped rectangle the size of the split view to use for drawing later
var splitScreenRect = Rectangle(x: 0.0, y: 0.0, width: Float(screenPlayer1.texture.width), height: Float(-screenPlayer1.texture.height))

// Grid data
let count: Float = 5  // An int in C; a Float here so it multiplies with spacing
let spacing: Float = 4

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // If anyone moves this frame, how far will they move based on the time since the last frame
    // this moves things at 10 world units per second, regardless of the actual FPS
    let offsetThisFrame: Float = 10.0*GetFrameTime()

    // Move Player1 forward and backwards (no turning)
    if IsKeyDown(.w) {
        cameraPlayer1.position.z += offsetThisFrame
        cameraPlayer1.target.z += offsetThisFrame
    } else if IsKeyDown(.s) {
        cameraPlayer1.position.z -= offsetThisFrame
        cameraPlayer1.target.z -= offsetThisFrame
    }

    // Move Player2 forward and backwards (no turning)
    if IsKeyDown(.up) {
        cameraPlayer2.position.x += offsetThisFrame
        cameraPlayer2.target.x += offsetThisFrame
    } else if IsKeyDown(.down) {
        cameraPlayer2.position.x -= offsetThisFrame
        cameraPlayer2.target.x -= offsetThisFrame
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // Draw Player1 view to the render texture
    BeginTextureMode(screenPlayer1)
        ClearBackground(.skyBlue)

        BeginMode3D(cameraPlayer1)

            // Draw scene: grid of cube trees on a plane to make a "world"
            DrawPlane(Vector3(x: 0, y: 0, z: 0), Vector2(x: 50, y: 50), .beige)  // Simple world plane

            for x in stride(from: -count*spacing, through: count*spacing, by: spacing) {
                for z in stride(from: -count*spacing, through: count*spacing, by: spacing) {
                    DrawCube(Vector3(x: x, y: 1.5, z: z), 1, 1, 1, .lime)
                    DrawCube(Vector3(x: x, y: 0.5, z: z), 0.25, 1, 0.25, .brown)
                }
            }

            // Draw a cube at each player's position
            DrawCube(cameraPlayer1.position, 1, 1, 1, .red)
            DrawCube(cameraPlayer2.position, 1, 1, 1, .blue)

        EndMode3D()

        DrawRectangle(0, 0, GetScreenWidth()/2, 40, Fade(.rayWhite, 0.8))
        DrawText("PLAYER1: W/S to move", 10, 10, 20, .maroon)

    EndTextureMode()

    // Draw Player2 view to the render texture
    BeginTextureMode(screenPlayer2)
        ClearBackground(.skyBlue)

        BeginMode3D(cameraPlayer2)

            // Draw scene: grid of cube trees on a plane to make a "world"
            DrawPlane(Vector3(x: 0, y: 0, z: 0), Vector2(x: 50, y: 50), .beige)  // Simple world plane

            for x in stride(from: -count*spacing, through: count*spacing, by: spacing) {
                for z in stride(from: -count*spacing, through: count*spacing, by: spacing) {
                    DrawCube(Vector3(x: x, y: 1.5, z: z), 1, 1, 1, .lime)
                    DrawCube(Vector3(x: x, y: 0.5, z: z), 0.25, 1, 0.25, .brown)
                }
            }

            // Draw a cube at each player's position
            DrawCube(cameraPlayer1.position, 1, 1, 1, .red)
            DrawCube(cameraPlayer2.position, 1, 1, 1, .blue)

        EndMode3D()

        DrawRectangle(0, 0, GetScreenWidth()/2, 40, Fade(.rayWhite, 0.8))
        DrawText("PLAYER2: UP/DOWN to move", 10, 10, 20, .darkBlue)

    EndTextureMode()

    // Draw both views render textures to the screen side by side
    BeginDrawing()
        ClearBackground(.black)

        DrawTextureRec(screenPlayer1.texture, splitScreenRect, Vector2(x: 0, y: 0), .white)
        DrawTextureRec(screenPlayer2.texture, splitScreenRect, Vector2(x: Float(screenWidth)/2.0, y: 0), .white)

        DrawRectangle(GetScreenWidth()/2 - 2, 0, 4, GetScreenHeight(), .lightGray)
    EndDrawing()
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(screenPlayer1)  // Unload render texture
UnloadRenderTexture(screenPlayer2)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
