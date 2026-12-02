/*******************************************************************************************
*
*   raylib [models] example - yaw pitch roll
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.8, last time updated with raylib 4.0
*
*   Example contributed by Berni (@Berni8k) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Berni (@Berni8k) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_yaw_pitch_roll.c.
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

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
// A material's maps are a C array, indexed by the enum's raw value
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

//SetConfigFlags(FLAG_MSAA_4X_HINT | FLAG_WINDOW_HIGHDPI);
InitWindow(screenWidth, screenHeight, "raylib [models] example - yaw pitch roll")

var camera = Camera()
camera.position = Vector3(x: 0.0, y: 50.0, z: -120.0)  // Camera position perspective
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 30.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera type

var model: Model = LoadModel(resourcePath("models/obj/plane.obj"))  // Load model
let texture: Texture2D = LoadTexture(resourcePath("models/obj/plane_diffuse.png"))  // Load model texture

SetTextureWrap(texture, .repeat)  // Force Repeat to avoid issue on Web version

model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set map diffuse texture

var pitch: Float = 0.0
var roll: Float = 0.0
var yaw: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Plane pitch (x-axis) controls
    if IsKeyDown(.down) { pitch += 0.6 }
    else if IsKeyDown(.up) { pitch -= 0.6 }
    else {
        if pitch > 0.3 { pitch -= 0.3 }
        else if pitch < -0.3 { pitch += 0.3 }
    }

    // Plane yaw (y-axis) controls
    if IsKeyDown(.s) { yaw -= 1.0 }
    else if IsKeyDown(.a) { yaw += 1.0 }
    else {
        if yaw > 0.0 { yaw -= 0.5 }
        else if yaw < 0.0 { yaw += 0.5 }
    }

    // Plane roll (z-axis) controls
    if IsKeyDown(.left) { roll -= 1.0 }
    else if IsKeyDown(.right) { roll += 1.0 }
    else {
        if roll > 0.0 { roll -= 0.5 }
        else if roll < 0.0 { roll += 0.5 }
    }

    // Tranformation matrix for rotations
    model.transform = MatrixRotateXYZ(Vector3(x: DEG2RAD*pitch, y: DEG2RAD*yaw, z: DEG2RAD*roll))
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw 3D model (recomended to draw 3D always before 2D)
        BeginMode3D(camera)

            DrawModel(model, Vector3(x: 0.0, y: -8.0, z: 0.0), 1.0, .white)  // Draw 3d model with texture
            DrawGrid(10, 10.0)

        EndMode3D()

        // Draw controls info
        DrawRectangle(30, 370, 260, 70, Fade(.green, 0.5))
        DrawRectangleLines(30, 370, 260, 70, Fade(.darkGreen, 0.5))
        DrawText("Pitch controlled with: KEY_UP / KEY_DOWN", 40, 380, 10, .darkGray)
        DrawText("Roll controlled with: KEY_LEFT / KEY_RIGHT", 40, 400, 10, .darkGray)
        DrawText("Yaw controlled with: KEY_A / KEY_S", 40, 420, 10, .darkGray)

        DrawText("(c) WWI Plane Model created by GiaHanLam", screenWidth - 240, screenHeight - 20, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(model)  // Unload model data
UnloadTexture(texture)  // Unload texture data

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
