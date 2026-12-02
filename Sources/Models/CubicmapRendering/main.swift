/*******************************************************************************************
*
*   raylib [models] example - cubicmap rendering
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.8, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_cubicmap_rendering.c.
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

InitWindow(screenWidth, screenHeight, "raylib [models] example - cubicmap rendering")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 16.0, y: 14.0, z: 16.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

let image: Image = LoadImage(resourcePath("cubicmap.png"))  // Load cubicmap image (RAM)
let cubicmap: Texture2D = LoadTextureFromImage(image)  // Convert image to texture to display (VRAM)

let mesh: Mesh = GenMeshCubicmap(image, Vector3(x: 1.0, y: 1.0, z: 1.0))
let model: Model = LoadModelFromMesh(mesh)

// NOTE: By default each cube is mapped to one part of texture atlas
let texture: Texture2D = LoadTexture(resourcePath("cubicmap_atlas.png"))  // Load map texture
model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set map diffuse texture

var mapPosition = Vector3(x: -16.0, y: 0.0, z: -8.0)  // Set model position

UnloadImage(image)  // Unload cubesmap image from RAM, already uploaded to VRAM

var pause = false  // Pause camera orbital rotation (and zoom)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.p) { pause = !pause }

    if !pause { UpdateCamera(&camera, .orbital) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawModel(model, mapPosition, 1.0, .white)

        EndMode3D()

        DrawTextureEx(cubicmap, Vector2(x: Float(screenWidth) - Float(cubicmap.width)*4.0 - 20, y: 20.0), 0.0, 4.0, .white)
        DrawRectangleLines(screenWidth - Int(cubicmap.width)*4 - 20, 20, Int(cubicmap.width)*4, Int(cubicmap.height)*4, .green)

        DrawText("cubicmap image used to", 658, 90, 10, .gray)
        DrawText("generate map 3d model", 658, 104, 10, .gray)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(cubicmap)  // Unload cubicmap texture
UnloadTexture(texture)  // Unload map texture
UnloadModel(model)  // Unload map model

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
