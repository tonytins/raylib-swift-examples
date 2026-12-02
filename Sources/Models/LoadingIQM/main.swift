/*******************************************************************************************
*
*   raylib [models] example - loading iqm
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.5
*
*   Example contributed by Culacant (@culacant) and reviewed by Ramon Santamaria (@raysan5)
*
*   NOTES: To export an IQM model from blender, make sure it is not posed, the vertices need
*   to be in the same position as they would be in edit mode and the scale of the models is
*   set to 0; scaling can be set from the export menu
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Culacant (@culacant) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_loading_iqm.c.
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

// A ModelAnimation's name is a C char[32], which Swift imports as a tuple of 32 CChars
func AnimationName(_ animation: ModelAnimation) -> String {
    withUnsafeBytes(of: animation.name) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
}

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
// A material's maps are a C array, indexed by the enum's raw value
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - loading iqm")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 10.0, y: 10.0, z: 10.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 4.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera mode type

let model: Model = LoadModel(resourcePath("models/iqm/guy.iqm"))  // Load the animated model mesh and basic data
let texture: Texture2D = LoadTexture(resourcePath("models/iqm/guytex.png"))  // Load model texture and set material
SetMaterialTexture(&model.materials[0], MATERIAL_MAP_DIFFUSE, texture)  // Set model material map texture
let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position

// Load animation data
// LoadModelAnimations writes the count through an int pointer, so it's an Int32
var animCount: Int32 = 0
guard let anims = LoadModelAnimations(resourcePath("models/iqm/guyanim.iqm"), &animCount), animCount > 0 else {
    fatalError("Couldn't load animations from models/iqm/guyanim.iqm")
}

// Animation playing variables
var animIndex = 0  // Current animation playing
var animCurrentFrame: Float = 0.0  // Current animation frame (supporting interpolated frames)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Play animation when spacebar is held down
    animCurrentFrame += 1.0
    UpdateModelAnimation(model, anims[0], animCurrentFrame)
    if animCurrentFrame >= Float(anims[0].keyframeCount) { animCurrentFrame = 0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawModelEx(model, position, Vector3(x: 1.0, y: 0.0, z: 0.0), -90.0, Vector3(x: 1.0, y: 1.0, z: 1.0), .white)

            DrawGrid(10, 1.0)

        EndMode3D()

        DrawText("Current animation: \(AnimationName(anims[animIndex]))", 10, 10, 20, .maroon)
        DrawText("(c) Guy IQM 3D model by @culacant", screenWidth - 200, screenHeight - 20, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Unload texture
UnloadModelAnimations(anims, Int(animCount))  // Unload model animations data
UnloadModel(model)  // Unload model

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
