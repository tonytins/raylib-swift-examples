/*******************************************************************************************
*
*   raylib [models] example - waving cubes
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.7
*
*   Example contributed by Codecat (@codecat) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Codecat (@codecat) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_waving_cubes.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - waving cubes")

// Initialize the camera
var camera = Camera3D()
camera.position = Vector3(x: 30.0, y: 20.0, z: 30.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 70.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Specify the amount of blocks in each direction
let numBlocks = 15

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let time: Double = GetTime()

    // Calculate time scale for cube position and size
    let scale: Float = (2.0 + Float(sin(time)))*0.7

    // Move camera around the scene
    let cameraTime: Double = time*0.3
    camera.position.x = Float(cos(cameraTime))*40.0
    camera.position.z = Float(sin(cameraTime))*40.0
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawGrid(10, 5.0)

            for x in 0..<numBlocks {
                for y in 0..<numBlocks {
                    for z in 0..<numBlocks {
                        // Scale of the blocks depends on x/y/z positions
                        let blockScale = Float(x + y + z)/30.0

                        // Scatter makes the waving effect by adding blockScale over time
                        let scatter: Float = sinf(blockScale*20.0 + Float(time*4.0))

                        // Calculate the cube position
                        let half = Float(numBlocks)/2
                        let cubePos = Vector3(
                            x: (Float(x) - half)*(scale*3.0) + scatter,
                            y: (Float(y) - half)*(scale*2.0) + scatter,
                            z: (Float(z) - half)*(scale*3.0) + scatter
                        )

                        // Pick a color with a hue depending on cube position for the rainbow color effect
                        // NOTE: This function is quite costly to be done per cube and frame,
                        // pre-catching the results into a separate array could improve performance
                        let cubeColor: Color = ColorFromHSV(Float(((x + y + z)*18)%360), 0.75, 0.9)

                        // Calculate cube size
                        let cubeSize: Float = (2.4 - scale)*blockScale

                        // And finally, draw the cube!
                        DrawCube(cubePos, cubeSize, cubeSize, cubeSize, cubeColor)
                    }
                }
            }

        EndMode3D()

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
