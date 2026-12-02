/*******************************************************************************************
*
*   raylib [models] example - geometric shapes
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.0, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_geometric_shapes.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - geometric shapes")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 0.0, y: 10.0, z: 10.0)
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 45.0
camera.projection = .perspective

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // TODO: Update your variables here
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawCube(Vector3(x: -4.0, y: 0.0, z: 2.0), 2.0, 5.0, 2.0, .red)
            DrawCubeWires(Vector3(x: -4.0, y: 0.0, z: 2.0), 2.0, 5.0, 2.0, .gold)
            DrawCubeWires(Vector3(x: -4.0, y: 0.0, z: -2.0), 3.0, 6.0, 2.0, .maroon)

            DrawSphere(Vector3(x: -1.0, y: 0.0, z: -2.0), 1.0, .green)
            DrawSphereWires(Vector3(x: 1.0, y: 0.0, z: 2.0), 2.0, 16, 16, .lime)

            DrawCylinder(Vector3(x: 4.0, y: 0.0, z: -2.0), 1.0, 2.0, 3.0, 4, .skyBlue)
            DrawCylinderWires(Vector3(x: 4.0, y: 0.0, z: -2.0), 1.0, 2.0, 3.0, 4, .darkBlue)
            DrawCylinderWires(Vector3(x: 4.5, y: -1.0, z: 2.0), 1.0, 1.0, 2.0, 6, .brown)

            DrawCylinder(Vector3(x: 1.0, y: 0.0, z: -4.0), 0.0, 1.5, 3.0, 8, .gold)
            DrawCylinderWires(Vector3(x: 1.0, y: 0.0, z: -4.0), 0.0, 1.5, 3.0, 8, .pink)

            DrawCapsule     (Vector3(x: -3.0, y: 1.5, z: -4.0), Vector3(x: -4.0, y: -1.0, z: -4.0), 1.2, 8, 8, .violet)
            DrawCapsuleWires(Vector3(x: -3.0, y: 1.5, z: -4.0), Vector3(x: -4.0, y: -1.0, z: -4.0), 1.2, 8, 8, .purple)

            DrawGrid(10, 1.0)  // Draw a grid

        EndMode3D()

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
