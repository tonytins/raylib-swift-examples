/*******************************************************************************************
*
*   raylib [core] example - 3d camera free
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 1.3
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_3d_camera_free.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - 3d camera free")

// Define the camera to look into our 3d world
var camera = Camera3D()
camera.position = Vector3(x: 10.0, y: 10.0, z: 10.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = Int32(CameraProjection.perspective.rawValue)  // Camera projection type

var cubePosition = Vector3(x: 0.0, y: 0.0, z: 0.0)

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .free)

    if IsKeyPressed(.z) { camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0) }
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

        DrawRectangle( 10, 10, 320, 93, Fade(.skyBlue, 0.5))
        DrawRectangleLines( 10, 10, 320, 93, .blue)

        DrawText("Free camera default controls:", 20, 20, 10, .black)
        DrawText("- Mouse Wheel to Zoom in-out", 40, 40, 10, .darkGray)
        DrawText("- Mouse Wheel Pressed to Pan", 40, 60, 10, .darkGray)
        DrawText("- Z to zoom to (0, 0, 0)", 40, 80, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
