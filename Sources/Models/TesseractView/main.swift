/*******************************************************************************************
*
*   raylib [models] example - tesseract view
*
*   NOTE: This example only works on platforms that support drag & drop (Windows, Linux, OSX, Html5?)
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Timothy van der Valk (@arceryz) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2024-2025 Timothy van der Valk (@arceryz) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_tesseract_view.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - tesseract view")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 4.0, y: 4.0, z: 4.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 0.0, z: 1.0)  // Camera up vector (rotation towards target)
camera.fovy = 50.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera mode type

// Find the coordinates by setting XYZW to +-1
let tesseract: [Vector4] = [
    Vector4(x: 1, y: 1, z: 1, w: 1), Vector4(x: 1, y: 1, z: 1, w: -1),
    Vector4(x: 1, y: 1, z: -1, w: 1), Vector4(x: 1, y: 1, z: -1, w: -1),
    Vector4(x: 1, y: -1, z: 1, w: 1), Vector4(x: 1, y: -1, z: 1, w: -1),
    Vector4(x: 1, y: -1, z: -1, w: 1), Vector4(x: 1, y: -1, z: -1, w: -1),
    Vector4(x: -1, y: 1, z: 1, w: 1), Vector4(x: -1, y: 1, z: 1, w: -1),
    Vector4(x: -1, y: 1, z: -1, w: 1), Vector4(x: -1, y: 1, z: -1, w: -1),
    Vector4(x: -1, y: -1, z: 1, w: 1), Vector4(x: -1, y: -1, z: 1, w: -1),
    Vector4(x: -1, y: -1, z: -1, w: 1), Vector4(x: -1, y: -1, z: -1, w: -1),
]

var rotation: Float = 0.0
var transformed = Array(repeating: Vector3(), count: 16)
var wValues = Array(repeating: Float(0), count: 16)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    rotation = DEG2RAD*45.0*Float(GetTime())

    for i in 0..<16 {
        var p: Vector4 = tesseract[i]

        // Rotate the XW part of the vector
        let rotXW: Vector2 = Vector2Rotate(Vector2(x: p.x, y: p.w), rotation)
        p.x = rotXW.x
        p.w = rotXW.y

        // Projection from XYZW to XYZ from perspective point (0, 0, 0, 3)
        // NOTE: Trace a ray from (0, 0, 0, 3) > p and continue until W = 0
        let c: Float = 3.0/(3.0 - p.w)
        p.x = c*p.x
        p.y = c*p.y
        p.z = c*p.z

        // Split XYZ coordinate and W values later for drawing
        transformed[i] = Vector3(x: p.x, y: p.y, z: p.z)
        wValues[i] = p.w
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)
            for i in 0..<16 {
                // Draw spheres to indicate the W value
                DrawSphere(transformed[i], fabsf(wValues[i]*0.1), .red)

                for j in 0..<16 {
                    // Two lines are connected if they differ by 1 coordinate
                    // This way we dont have to keep an edge list
                    let v1: Vector4 = tesseract[i]
                    let v2: Vector4 = tesseract[j]
                    // C adds up the comparisons, which are ints; Swift's are Bools, so count them
                    let diff = [v1.x == v2.x, v1.y == v2.y, v1.z == v2.z, v1.w == v2.w].filter { $0 }.count

                    // Draw only differing by 1 coordinate and the lower index only (duplicate lines)
                    if diff == 3 && i < j { DrawLine3D(transformed[i], transformed[j], .maroon) }
                }
            }
        EndMode3D()

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
