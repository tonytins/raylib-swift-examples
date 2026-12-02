/*******************************************************************************************
*
*   raylib [core] example - 3d picking
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_3d_picking.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - 3d picking")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 10.0, y: 10.0, z: 10.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = Int32(CameraProjection.perspective.rawValue)  // Camera projection type

var cubePosition = Vector3(x: 0.0, y: 1.0, z: 0.0)
var cubeSize = Vector3(x: 2.0, y: 2.0, z: 2.0)

var ray = Ray()  // Picking line ray
var collision = RayCollision()  // Ray collision hit info

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsCursorHidden() { UpdateCamera(&camera, .firstPerson) }

    // Toggle camera controls
    if IsMouseButtonPressed(.right) {
        if IsCursorHidden() { EnableCursor() }
        else { DisableCursor() }
    }

    if IsMouseButtonPressed(.left) {
        if !collision.hit {
            ray = GetScreenToWorldRay(GetMousePosition(), camera)

            // Check collision between ray and box
            collision = GetRayCollisionBox(ray, BoundingBox(min: Vector3(x: cubePosition.x - cubeSize.x/2, y: cubePosition.y - cubeSize.y/2, z: cubePosition.z - cubeSize.z/2), max: Vector3(x: cubePosition.x + cubeSize.x/2, y: cubePosition.y + cubeSize.y/2, z: cubePosition.z + cubeSize.z/2)))
        } else { collision.hit = false }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            if collision.hit {
                DrawCube(cubePosition, cubeSize.x, cubeSize.y, cubeSize.z, .red)
                DrawCubeWires(cubePosition, cubeSize.x, cubeSize.y, cubeSize.z, .maroon)

                DrawCubeWires(cubePosition, cubeSize.x + 0.2, cubeSize.y + 0.2, cubeSize.z + 0.2, .green)
            } else {
                DrawCube(cubePosition, cubeSize.x, cubeSize.y, cubeSize.z, .gray)
                DrawCubeWires(cubePosition, cubeSize.x, cubeSize.y, cubeSize.z, .darkGray)
            }

            DrawRay(ray, .maroon)
            DrawGrid(10, 1.0)

        EndMode3D()

        DrawText("Try clicking on the box with your mouse!", 240, 10, 20, .darkGray)

        if collision.hit { DrawText("BOX SELECTED", (screenWidth - MeasureText("BOX SELECTED", 30))/2, Int(Float(screenHeight)*0.1), 30, .green) }

        DrawText("Right click mouse to toggle camera controls", 10, 430, 10, .gray)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
