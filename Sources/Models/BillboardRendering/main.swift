/*******************************************************************************************
*
*   raylib [models] example - billboard rendering
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_billboard_rendering.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/models folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - billboard rendering")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 5.0, y: 4.0, z: 5.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 2.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

let bill: Texture2D = LoadTexture(resourcePath("billboard.png"))  // Our billboard texture
var billPositionStatic = Vector3(x: 0.0, y: 2.0, z: 0.0)  // Position of static billboard
var billPositionRotating = Vector3(x: 1.0, y: 2.0, z: 1.0)  // Position of rotating billboard

// Entire billboard texture, source is used to take a segment from a larger texture
var source = Rectangle(x: 0.0, y: 0.0, width: Float(bill.width), height: Float(bill.height))

// NOTE: Billboard locked on axis-Y
var billUp = Vector3(x: 0.0, y: 1.0, z: 0.0)

// Set the height of the rotating billboard to 1.0 with the aspect ratio fixed
var size = Vector2(x: source.width/source.height, y: 1.0)

// Rotate around origin
// Here we choose to rotate around the image center
var origin: Vector2 = Vector2Scale(size, 0.5)

// Distance is needed for the correct billboard draw order
// Larger distance (further away from the camera) should be drawn prior to smaller distance
var distanceStatic: Float = 0
var distanceRotating: Float = 0
var rotation: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    rotation += 0.4
    distanceStatic = Vector3Distance(camera.position, billPositionStatic)
    distanceRotating = Vector3Distance(camera.position, billPositionRotating)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawGrid(10, 1.0)  // Draw a grid

            // Draw order matters!
            if distanceStatic > distanceRotating {
                DrawBillboard(camera, bill, billPositionStatic, 2.0, .white)
                DrawBillboardPro(camera, bill, source, billPositionRotating, billUp, size, origin, rotation, .white)
            } else {
                DrawBillboardPro(camera, bill, source, billPositionRotating, billUp, size, origin, rotation, .white)
                DrawBillboard(camera, bill, billPositionStatic, 2.0, .white)
            }

        EndMode3D()

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(bill)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
