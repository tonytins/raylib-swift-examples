/*******************************************************************************************
*
*   raylib [models] example - loading gltf
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   LIMITATIONS:
*     - Only supports 1 armature per file, and skips loading it if there are multiple armatures
*     - Only supports linear interpolation (default method in Blender when checked
*       "Always Sample Animations" when exporting a GLTF file)
*     - Only supports translation/rotation/scale animation channel.path,
*       weights not considered (i.e. morph targets)
*
*   Example originally created with raylib 3.7, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2020-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_loading_gltf.c.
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

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - loading gltf")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 6.0, y: 6.0, z: 6.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 2.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load model
let model: Model = LoadModel(resourcePath("models/gltf/robot.glb"))
let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model world position

// Load model animations
// LoadModelAnimations writes the count through an int pointer, so it's an Int32
var animCount: Int32 = 0
guard let anims = LoadModelAnimations(resourcePath("models/gltf/robot.glb"), &animCount), animCount > 0 else {
    fatalError("Couldn't load animations from models/gltf/robot.glb")
}

// Animation playing variables
var animIndex = 0  // Current animation playing
var animCurrentFrame = 0  // Current animation frame

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Select current animation
    if IsKeyPressed(.right) { animIndex = (animIndex + 1)%Int(animCount) }
    else if IsKeyPressed(.left) { animIndex = (animIndex + Int(animCount) - 1)%Int(animCount) }

    // Update model animation
    animCurrentFrame = (animCurrentFrame + 1)%Int(anims[animIndex].keyframeCount)
    UpdateModelAnimation(model, anims[animIndex], Float(animCurrentFrame))
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawModel(model, position, 1.0, .white)

            DrawGrid(10, 1.0)

        EndMode3D()

        DrawText("Current animation: \(AnimationName(anims[animIndex]))", 10, 40, 20, .maroon)
        DrawText("Use the LEFT/RIGHT keys to switch animation", 10, 10, 20, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModelAnimations(anims, Int(animCount))  // Unload model animations data
UnloadModel(model)  // Unload model

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
