/*******************************************************************************************
*
*   raylib [models] example - animation gpu skinning
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by Daniel Holden (@orangeduck) and reviewed by Ramon Santamaria (@raysan5)
*
*   WARNING: GPU skinning must be enabled in raylib with a compilation flag,
*   if not enabled, CPU skinning will be used instead
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2024-2025 Daniel Holden (@orangeduck)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_animation_gpu_skinning.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory; only the desktop
*   (GLSL 330) shaders are included.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads resourcePath("...") relative to the working
// directory, which only works when run from the examples/models folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shaders are copied.
let GLSL_VERSION = 330

// A ModelAnimation's name is a C char[32], which Swift imports as a tuple of 32 CChars
func AnimationName(_ animation: ModelAnimation) -> String {
    withUnsafeBytes(of: animation.name) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - animation gpu skinning")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 5.0, y: 5.0, z: 5.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load gltf model
var model: Model = LoadModel(resourcePath("models/gltf/greenman.glb"))  // Load character model
let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position

// Load skinning shader
// WARNING: GPU skinning must be enabled in raylib with a compilation flag,
// if not enabled, CPU skinning will be used instead
let skinningShader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/skinning.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/skinning.fs"))
model.materials[1].shader = skinningShader

// Load gltf model animations
// LoadModelAnimations writes the count through an int pointer, so it's an Int32
var animCount: Int32 = 0
guard let anims = LoadModelAnimations(resourcePath("models/gltf/greenman.glb"), &animCount), animCount > 0 else {
    fatalError("Couldn't load animations from models/gltf/greenman.glb")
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
UnloadModelAnimations(anims, Int(animCount))  // Unload model animation
UnloadModel(model)  // Unload model and meshes/material
UnloadShader(skinningShader)  // Unload GPU skinning shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
