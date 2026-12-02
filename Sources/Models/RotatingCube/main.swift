/*******************************************************************************************
*
*   raylib [models] example - rotating cube
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Jopestpe (@jopestpe)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Jopestpe (@jopestpe)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_rotating_cube.c.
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

InitWindow(screenWidth, screenHeight, "raylib [models] example - rotating cube")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 0.0, y: 3.0, z: 3.0)
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 45.0
camera.projection = .perspective

// Load image to create texture for the cube
let model: Model = LoadModelFromMesh(GenMeshCube(1.0, 1.0, 1.0))
let img: Image = LoadImage(resourcePath("cubicmap_atlas.png"))
let crop: Image = ImageFromImage(img, Rectangle(x: 0, y: Float(img.height)/2.0, width: Float(img.width)/2.0, height: Float(img.height)/2.0))
let texture: Texture2D = LoadTextureFromImage(crop)
UnloadImage(img)
UnloadImage(crop)

model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture

var rotation: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    rotation += 1.0
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            // Draw model defining: position, size, rotation-axis, rotation (degrees), size, and tint-color
            DrawModelEx(model, Vector3(x: 0.0, y: 0.0, z: 0.0), Vector3(x: 0.5, y: 1.0, z: 0.0), rotation, Vector3(x: 1.0, y: 1.0, z: 1.0), .white)

            DrawGrid(10, 1.0)

        EndMode3D()

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Unload texture
UnloadModel(model)  // Unload model

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
