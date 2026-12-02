/*******************************************************************************************
*
*   raylib [models] example - loading
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   NOTE: raylib supports multiple models file formats:
*
*     - OBJ  > Text file format. Must include vertex position-texcoords-normals information,
*              if .obj references some .mtl materials file, it will be tried to be loaded
*     - GLTF/GLB > Text/binary file formats. Includes lot of information and it could
*              also reference external files, mesh and materials data will be tried to be loaded
*     - IQM  > Binary file format. Includes mesh vertex data but also animation data,
*              meshes and animation data can be loaded
*     - VOX  > Binary file format. MagikaVoxel mesh format:
*              https://github.com/ephtracy/voxel-model/blob/master/MagicaVoxel-file-format-vox.txt
*     - M3D  > Binary file format. Model 3D format:
*              https://bztsrc.gitlab.io/model3d
*
*   Example originally created with raylib 2.0, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_loading.c.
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

InitWindow(screenWidth, screenHeight, "raylib [models] example - loading")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 50.0, y: 50.0, z: 50.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 12.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera mode type

var model: Model = LoadModel(resourcePath("models/obj/castle.obj"))  // Load model
var texture: Texture2D = LoadTexture(resourcePath("models/obj/castle_diffuse.png"))  // Load model texture
model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set map diffuse texture

var position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position

var bounds: BoundingBox = GetMeshBoundingBox(model.meshes[0])  // Set model bounds

// NOTE: bounds are calculated from the original size of the model,
// if model is scaled on drawing, bounds must be also scaled

var selected = false  // Selected object flag

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Load new models/textures on drag&drop
    if IsFileDropped() {
        let droppedFiles = LoadDroppedFiles()

        if droppedFiles.count == 1 {  // Only support one file dropped
            if IsFileExtension(droppedFiles.paths[0], ".obj") || IsFileExtension(droppedFiles.paths[0], ".gltf") || IsFileExtension(droppedFiles.paths[0], ".glb") || IsFileExtension(droppedFiles.paths[0], ".vox") || IsFileExtension(droppedFiles.paths[0], ".iqm") || IsFileExtension(droppedFiles.paths[0], ".m3d") {  // Model file formats supported
                UnloadModel(model)  // Unload previous model
                model = LoadModel(droppedFiles.paths[0])  // Load new model
                model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set current map diffuse texture

                bounds = GetMeshBoundingBox(model.meshes[0])

                // Move camera position from target enough distance to visualize model properly
                camera.position.x = bounds.max.x + 10.0
                camera.position.y = bounds.max.y + 10.0
                camera.position.z = bounds.max.z + 10.0
            } else if IsFileExtension(droppedFiles.paths[0], ".png") {  // Texture file formats supported
                // Unload current model texture and load new one
                UnloadTexture(texture)
                texture = LoadTexture(droppedFiles.paths[0])
                model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture
            }
        }

        UnloadDroppedFiles(droppedFiles)  // Unload filepaths from memory
    }

    // Select model on mouse click
    if IsMouseButtonPressed(.left) {
        // Check collision between ray and box
        if GetRayCollisionBox(GetScreenToWorldRay(GetMousePosition(), camera), bounds).hit { selected = !selected }
        else { selected = false }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawModel(model, position, 1.0, .white)  // Draw 3d model with texture

            DrawGrid(20, 10.0)  // Draw a grid

            if selected { DrawBoundingBox(bounds, .green) }  // Draw selection box

        EndMode3D()

        DrawText("Drag & drop model to load mesh/texture.", 10, GetScreenHeight() - 20, 10, .darkGray)
        if selected { DrawText("MODEL SELECTED", GetScreenWidth() - 110, 10, 10, .green) }

        DrawText("(c) Castle 3D model by Alberto Cano", screenWidth - 200, screenHeight - 20, 10, .gray)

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
