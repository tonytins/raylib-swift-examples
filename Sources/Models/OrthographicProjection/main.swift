/*******************************************************************************************
*
*   raylib [models] example - orthographic projection
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 2.0, last time updated with raylib 3.7
*
*   Example contributed by Max Danielsson (@autious) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2018-2025 Max Danielsson (@autious) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_orthographic_projection.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let FOVY_PERSPECTIVE: Float = 45.0
let WIDTH_ORTHOGRAPHIC: Float = 10.0

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - orthographic projection")

// Define the camera to look into our 3d world
var camera = Camera(position: Vector3(x: 0.0, y: 10.0, z: 10.0), target: Vector3(x: 0.0, y: 0.0, z: 0.0), up: Vector3(x: 0.0, y: 1.0, z: 0.0), fovy: FOVY_PERSPECTIVE, projection: .perspective)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.space) {
        if camera.projection == .perspective {
            camera.fovy = WIDTH_ORTHOGRAPHIC
            camera.projection = .orthographic
        } else {
            camera.fovy = FOVY_PERSPECTIVE
            camera.projection = .perspective
        }
    }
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

            DrawGrid(10, 1.0)  // Draw a grid

        EndMode3D()

        DrawText("Press Spacebar to switch camera type", 10, GetScreenHeight() - 30, 20, .darkGray)

        if camera.projection == .orthographic { DrawText("ORTHOGRAPHIC", 10, 40, 20, .black) }
        else if camera.projection == .perspective { DrawText("PERSPECTIVE", 10, 40, 20, .black) }

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
