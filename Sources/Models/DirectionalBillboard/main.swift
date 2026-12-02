/*******************************************************************************************
*
*   raylib [models] example - directional billboard
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Robin (@RobinsAviary) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Robin (@RobinsAviary)
*   Killbot art by patvanmackelberg https://opengameart.org/content/killbot-8-directional under CC0
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_directional_billboard.c.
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

InitWindow(screenWidth, screenHeight, "raylib [models] example - directional billboard")

// Set up the camera
var camera = Camera()
camera.position = Vector3(x: 2.0, y: 1.0, z: 2.0)  // Starting position
camera.target = Vector3(x: 0.0, y: 0.5, z: 0.0)  // Target position
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Up vector
camera.fovy = 45.0  // FOV
camera.projection = .perspective  // Projection type (Standard 3D perspective)

// Load billboard texture
let skillbot: Texture = LoadTexture(resourcePath("skillbot.png"))

// Timer to update animation
var anim_timer: Float = 0.0
// Animation frame
var anim = 0

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Update timer with delta time
    anim_timer += GetFrameTime()

    // Update frame index after a certain amount of time (half a second)
    if anim_timer > 0.5 {
        anim_timer = 0.0
        anim += 1
    }

    // Reset frame index to zero on overflow
    if anim >= 4 { anim = 0 }

    // Find the current direction frame based on the camera position to the billboard object
    var dir: Float = Float(floor(((Vector2Angle(Vector2(x: 2.0, y: 0.0), Vector2(x: camera.position.x, y: camera.position.z))/PI)*4.0) + 0.25))

    // Correct frame index if angle is negative
    if dir < 0.0 {
        dir = 8.0 - Float(abs(Int(dir)))
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

    ClearBackground(.rayWhite)

    BeginMode3D(camera)

        DrawGrid(10, 1.0)

        // Draw billboard pointing straight up to the sky, rotated relative to the camera and offset from the bottom
        DrawBillboardPro(camera, skillbot, Rectangle(x: 0.0 + (Float(anim)*24.0), y: 0.0 + (dir*24.0), width: 24.0, height: 24.0), Vector3Zero(), Vector3(x: 0.0, y: 1.0, z: 0.0), Vector2One(), Vector2(x: 0.5, y: 0.0), 0, .white)

    EndMode3D()

    // Render various variables for reference
    DrawText("animation: \(anim)", 10, 10, 20, .darkGray)
    DrawText(TextFormat("direction frame: %.0f", dir), 10, 40, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
// Unload billboard texture
UnloadTexture(skillbot)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
