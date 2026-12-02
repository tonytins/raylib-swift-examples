/*******************************************************************************************
*
*   raylib [models] example - box collisions
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_box_collisions.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - box collisions")

// Define the camera to look into our 3d world
var camera = Camera(position: Vector3(x: 0.0, y: 10.0, z: 10.0), target: Vector3(x: 0.0, y: 0.0, z: 0.0), up: Vector3(x: 0.0, y: 1.0, z: 0.0), fovy: 45.0, projection: .perspective)

var playerPosition = Vector3(x: 0.0, y: 1.0, z: 2.0)
var playerSize = Vector3(x: 1.0, y: 2.0, z: 1.0)
var playerColor = Color.green

var enemyBoxPos = Vector3(x: -4.0, y: 1.0, z: 0.0)
var enemyBoxSize = Vector3(x: 2.0, y: 2.0, z: 2.0)

var enemySpherePos = Vector3(x: 4.0, y: 0.0, z: 0.0)
var enemySphereSize: Float = 1.5

var collision = false

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------

    // Move player
    if IsKeyDown(.right) { playerPosition.x += 0.2 }
    else if IsKeyDown(.left) { playerPosition.x -= 0.2 }
    else if IsKeyDown(.down) { playerPosition.z += 0.2 }
    else if IsKeyDown(.up) { playerPosition.z -= 0.2 }

    collision = false

    // Check collisions player vs enemy-box
    if CheckCollisionBoxes( BoundingBox(min: Vector3(x: playerPosition.x - playerSize.x/2, y: playerPosition.y - playerSize.y/2, z: playerPosition.z - playerSize.z/2), max: Vector3(x: playerPosition.x + playerSize.x/2, y: playerPosition.y + playerSize.y/2, z: playerPosition.z + playerSize.z/2)), BoundingBox(min: Vector3(x: enemyBoxPos.x - enemyBoxSize.x/2, y: enemyBoxPos.y - enemyBoxSize.y/2, z: enemyBoxPos.z - enemyBoxSize.z/2), max: Vector3(x: enemyBoxPos.x + enemyBoxSize.x/2, y: enemyBoxPos.y + enemyBoxSize.y/2, z: enemyBoxPos.z + enemyBoxSize.z/2))) { collision = true }

    // Check collisions player vs enemy-sphere
    if CheckCollisionBoxSphere( BoundingBox(min: Vector3(x: playerPosition.x - playerSize.x/2, y: playerPosition.y - playerSize.y/2, z: playerPosition.z - playerSize.z/2), max: Vector3(x: playerPosition.x + playerSize.x/2, y: playerPosition.y + playerSize.y/2, z: playerPosition.z + playerSize.z/2)), enemySpherePos, enemySphereSize) { collision = true }

    if collision { playerColor = Color.red }
    else { playerColor = Color.green }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            // Draw enemy-box
            DrawCube(enemyBoxPos, enemyBoxSize.x, enemyBoxSize.y, enemyBoxSize.z, .gray)
            DrawCubeWires(enemyBoxPos, enemyBoxSize.x, enemyBoxSize.y, enemyBoxSize.z, .darkGray)

            // Draw enemy-sphere
            DrawSphere(enemySpherePos, enemySphereSize, .gray)
            DrawSphereWires(enemySpherePos, enemySphereSize, 16, 16, .darkGray)

            // Draw player
            DrawCubeV(playerPosition, playerSize, playerColor)

            DrawGrid(10, 1.0)  // Draw a grid

        EndMode3D()

        DrawText("Move player with arrow keys to collide", 220, 40, 20, .gray)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
