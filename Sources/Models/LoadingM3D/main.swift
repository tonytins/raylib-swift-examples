/*******************************************************************************************
*
*   raylib [models] example - loading m3d
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by bzt (@bztsrc) and reviewed by Ramon Santamaria (@raysan5)
*
*   NOTES:
*     - Model3D (M3D) fileformat specs: https://gitlab.com/bztsrc/model3d
*     - Bender M3D exported: https://gitlab.com/bztsrc/model3d/-/tree/master/blender
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2022-2025 bzt (@bztsrc)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_loading_m3d.c.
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

InitWindow(screenWidth, screenHeight, "raylib [models] example - loading m3d")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 1.5, y: 1.5, z: 1.5)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.4, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load model
let model: Model = LoadModel(resourcePath("models/m3d/cesium_man.m3d"))  // Load the animated model mesh and basic data
let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position

// Load animation data
// LoadModelAnimations writes the count through an int pointer, so it's an Int32
var animCount: Int32 = 0
guard let anims = LoadModelAnimations(resourcePath("models/m3d/cesium_man.m3d"), &animCount), animCount > 0 else {
    fatalError("Couldn't load animations from models/m3d/cesium_man.m3d")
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

    // Select current animation
    if IsKeyPressed(.right) { animIndex = (animIndex + 1)%Int(animCount) }
    else if IsKeyPressed(.left) { animIndex = (animIndex + Int(animCount) - 1)%Int(animCount) }

    // Update model animation
    animCurrentFrame += 1.0
    if animCurrentFrame >= Float(anims[animIndex].keyframeCount) { animCurrentFrame = 0.0 }
    UpdateModelAnimation(model, anims[animIndex], animCurrentFrame)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            // Draw 3d model with texture
            if !IsKeyDown(.space) { DrawModel(model, position, 1.0, .white) }
            else {
                // Draw the animated skeleton
                // Each keyframe's pose is a C pointer, so Swift sees it as optional; raylib loads one
                // for every keyframe, so it's never nil here
                DrawModelSkeleton(model.skeleton, anims[animIndex].keyframePoses[Int(animCurrentFrame)]!, 1.0, .red)
            }

            DrawGrid(10, 1.0)

        EndMode3D()

        DrawText("Current animation: \(AnimationName(anims[animIndex]))", 10, 10, 20, .lightGray)
        DrawText("Press SPACE to draw skeleton", 10, 40, 20, .maroon)
        DrawText("(c) CesiumMan model by KhronosGroup", GetScreenWidth() - 210, GetScreenHeight() - 20, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModelAnimations(anims, Int(animCount))  // Unload model animations data
UnloadModel(model)  // Unload model

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

// Draw model skeleton
func DrawModelSkeleton(_ skeleton: ModelSkeleton, _ pose: ModelAnimPose, _ scale: Float, _ color: Color) {
    // Loop to (boneCount - 1) because the last one is a special "no bone" bone,
    // needed to workaround buggy models without a -1, a cube is always drawn at the origin
    for i in 0..<Int(skeleton.boneCount) - 1 {
        // Display the frame-pose skeleton
        DrawCube(pose[i].translation, scale*0.05, scale*0.05, scale*0.05, color)

        if skeleton.bones[i].parent >= 0 {
            DrawLine3D(pose[i].translation, pose[Int(skeleton.bones[i].parent)].translation, color)
        }
    }
}
