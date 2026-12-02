/*******************************************************************************************
*
*   raylib [models] example - rlgl solar system
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: This example uses [rlgl] module functionality (pseudo-OpenGL 1.1 style coding)
*
*   Example originally created with raylib 2.5, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2018-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_rlgl_solar_system.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

let sunRadius: Float = 4.0
let earthRadius: Float = 0.6
let earthOrbitRadius: Float = 8.0
let moonRadius: Float = 0.16
let moonOrbitRadius: Float = 1.5

InitWindow(screenWidth, screenHeight, "raylib [models] example - rlgl solar system")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 16.0, y: 16.0, z: 16.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

var rotationSpeed: Float = 0.2  // General system rotation speed

var earthRotation: Float = 0.0  // Rotation of earth around itself (days) in degrees
var earthOrbitRotation: Float = 0.0  // Rotation of earth around the Sun (years) in degrees
var moonRotation: Float = 0.0  // Rotation of moon around itself
var moonOrbitRotation: Float = 0.0  // Rotation of moon around earth in degrees

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    earthRotation += (5.0*rotationSpeed)
    earthOrbitRotation += (365/360.0*(5.0*rotationSpeed)*rotationSpeed)
    moonRotation += (2.0*rotationSpeed)
    moonOrbitRotation += (8.0*rotationSpeed)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            rlPushMatrix()
                rlScalef(sunRadius, sunRadius, sunRadius)  // Scale Sun
                DrawSphereBasic(.gold)  // Draw the Sun
            rlPopMatrix()

            rlPushMatrix()
                rlRotatef(earthOrbitRotation, 0.0, 1.0, 0.0)  // Rotation for Earth orbit around Sun
                rlTranslatef(earthOrbitRadius, 0.0, 0.0)  // Translation for Earth orbit

                rlPushMatrix()
                    rlRotatef(earthRotation, 0.25, 1.0, 0.0)  // Rotation for Earth itself
                    rlScalef(earthRadius, earthRadius, earthRadius)  // Scale Earth

                    DrawSphereBasic(.blue)  // Draw the Earth
                rlPopMatrix()

                rlRotatef(moonOrbitRotation, 0.0, 1.0, 0.0)  // Rotation for Moon orbit around Earth
                rlTranslatef(moonOrbitRadius, 0.0, 0.0)  // Translation for Moon orbit
                rlRotatef(moonRotation, 0.0, 1.0, 0.0)  // Rotation for Moon itself
                rlScalef(moonRadius, moonRadius, moonRadius)  // Scale Moon

                DrawSphereBasic(.lightGray)  // Draw the Moon
            rlPopMatrix()

            // Some reference elements (not affected by previous matrix transformations)
            DrawCircle3D(Vector3(x: 0.0, y: 0.0, z: 0.0), earthOrbitRadius, Vector3(x: 1, y: 0, z: 0), 90.0, Fade(.red, 0.5))
            DrawGrid(20, 1.0)

        EndMode3D()

        DrawText("EARTH ORBITING AROUND THE SUN!", 400, 10, 20, .maroon)
        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//--------------------------------------------------------------------------------------------
// Module Functions Definition
//--------------------------------------------------------------------------------------------
// Draw sphere without any matrix transformation
// NOTE: Sphere is drawn in world position ( 0, 0, 0 ) with radius 1.0f
func DrawSphereBasic(_ color: Color) {
    let rings = 16
    let slices = 16

    // Make sure there is enough space in the internal render batch
    // buffer to store all required vertex, batch is reseted if required
    rlCheckRenderBatchLimit(Int32((rings + 2)*slices*6))

    // C writes each vertex out in full; Swift can't type-check expressions that long, so this
    // helper does the same math for the point at ring i, slice j
    func vertex(_ i: Int, _ j: Int) {
        let ringAngle = DEG2RAD*(270 + (180.0/Float(rings + 1))*Float(i))
        let sliceAngle = DEG2RAD*(Float(j)*360.0/Float(slices))
        rlVertex3f(cosf(ringAngle)*sinf(sliceAngle), sinf(ringAngle), cosf(ringAngle)*cosf(sliceAngle))
    }

    rlBegin(RL_TRIANGLES)
        rlColor4ub(color.r, color.g, color.b, color.a)

        for i in 0..<(rings + 2) {
            for j in 0..<slices {
                vertex(i, j)
                vertex(i + 1, j + 1)
                vertex(i + 1, j)

                vertex(i, j)
                vertex(i, j + 1)
                vertex(i + 1, j + 1)
            }
        }
    rlEnd()
}
