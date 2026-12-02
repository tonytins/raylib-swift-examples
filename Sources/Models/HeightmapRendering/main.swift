/*******************************************************************************************
*
*   raylib [models] example - heightmap rendering
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.8, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_heightmap_rendering.c.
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

InitWindow(screenWidth, screenHeight, "raylib [models] example - heightmap rendering")

// Define our custom camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 18.0, y: 21.0, z: 18.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

let image: Image = LoadImage(resourcePath("heightmap.png"))  // Load heightmap image (RAM)
let texture: Texture2D = LoadTextureFromImage(image)  // Convert image to texture (VRAM)

let mesh: Mesh = GenMeshHeightmap(image, Vector3(x: 16, y: 8, z: 16))  // Generate heightmap mesh (RAM and VRAM)
let model: Model = LoadModelFromMesh(mesh)  // Load model from generated mesh

model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set map diffuse texture
var mapPosition = Vector3(x: -8.0, y: 0.0, z: -8.0)  // Define model position

UnloadImage(image)  // Unload heightmap image from RAM, already uploaded to VRAM

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawModel(model, mapPosition, 1.0, .red)

            DrawGrid(20, 1.0)

        EndMode3D()

        DrawTexture(texture, screenWidth - Int(texture.width) - 20, 20, .white)
        DrawRectangleLines(screenWidth - Int(texture.width) - 20, 20, Int(texture.width), Int(texture.height), .green)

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
