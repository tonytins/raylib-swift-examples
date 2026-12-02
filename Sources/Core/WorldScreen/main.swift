/*******************************************************************************************
*
*   raylib [core] example - world screen
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 1.4
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_world_screen.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - world screen")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 10.0, y: 10.0, z: 10.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = Int32(CameraProjection.perspective.rawValue)  // Camera projection type

var cubePosition = Vector3(x: 0.0, y: 0.0, z: 0.0)
var cubeScreenPosition = Vector2(x: 0.0, y: 0.0)

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .thirdPerson)

    // Calculate cube screen space position (with a little offset to be in top)
    cubeScreenPosition = GetWorldToScreen(Vector3(x: cubePosition.x, y: cubePosition.y + 2.5, z: cubePosition.z), camera)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawCube(cubePosition, 2.0, 2.0, 2.0, .red)
            DrawCubeWires(cubePosition, 2.0, 2.0, 2.0, .maroon)

            DrawGrid(10, 1.0)

        EndMode3D()

        DrawText("Enemy: 100/100", Int(cubeScreenPosition.x) - MeasureText("Enemy: 100/100", 20)/2, Int(cubeScreenPosition.y), 20, .black)

        DrawText("Cube position in screen space coordinates: [\(Int(cubeScreenPosition.x)), \(Int(cubeScreenPosition.y))]", 10, 10, 20, .lime)
        DrawText("Text 2d should be always on top of the cube", 10, 40, 20, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
