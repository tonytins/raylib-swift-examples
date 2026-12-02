/*******************************************************************************************
*
*   raylib [models] example - bone socket
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by iP (@ipzaur) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2024-2025 iP (@ipzaur)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_bone_socket.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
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

// A bone's name is a C char[32], which Swift imports as a tuple of 32 CChars
func BoneName(_ bone: BoneInfo) -> String {
    withUnsafeBytes(of: bone.name) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
}

let BONE_SOCKETS = 3
let BONE_SOCKET_HAT = 0
let BONE_SOCKET_HAND_R = 1
let BONE_SOCKET_HAND_L = 2

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - bone socket")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 5.0, y: 5.0, z: 5.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 2.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load gltf model
var characterModel: Model = LoadModel(resourcePath("models/gltf/greenman.glb"))  // Load character model
let equipModel: [Model] = [
    LoadModel(resourcePath("models/gltf/greenman_hat.glb")),  // Index for the hat model is the same as BONE_SOCKET_HAT
    LoadModel(resourcePath("models/gltf/greenman_sword.glb")),  // Index for the sword model is the same as BONE_SOCKET_HAND_R
    LoadModel(resourcePath("models/gltf/greenman_shield.glb")),  // Index for the shield model is the same as BONE_SOCKET_HAND_L
]

var showEquip: [Bool] = [true, true, true]  // Toggle on/off equip

// Load gltf model animations
// LoadModelAnimations writes the count through an int pointer, so it's an Int32
var animsCount: Int32 = 0
var animIndex = 0
var animCurrentFrame = 0
guard let modelAnimations = LoadModelAnimations(resourcePath("models/gltf/greenman.glb"), &animsCount), animsCount > 0 else {
    fatalError("Couldn't load animations from models/gltf/greenman.glb")
}

// Indices of bones for sockets
var boneSocketIndex: [Int] = [-1, -1, -1]

// Search bones for sockets
for i in 0..<Int(characterModel.skeleton.boneCount) {
    if BoneName(characterModel.skeleton.bones[i]) == "socket_hat" {
        boneSocketIndex[BONE_SOCKET_HAT] = i
        continue
    }

    if BoneName(characterModel.skeleton.bones[i]) == "socket_hand_R" {
        boneSocketIndex[BONE_SOCKET_HAND_R] = i
        continue
    }

    if BoneName(characterModel.skeleton.bones[i]) == "socket_hand_L" {
        boneSocketIndex[BONE_SOCKET_HAND_L] = i
        continue
    }
}

let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position
var angle = 0  // Set angle for rotate character

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .thirdPerson)

    // Rotate character
    if IsKeyDown(.f) { angle = (angle + 1)%360 }
    else if IsKeyDown(.h) { angle = (360 + angle - 1)%360 }

    // Select current animation
    if IsKeyPressed(.t) { animIndex = (animIndex + 1)%Int(animsCount) }
    else if IsKeyPressed(.g) { animIndex = (animIndex + Int(animsCount) - 1)%Int(animsCount) }

    // Toggle shown of equip
    if IsKeyPressed(.one) { showEquip[BONE_SOCKET_HAT] = !showEquip[BONE_SOCKET_HAT] }
    if IsKeyPressed(.two) { showEquip[BONE_SOCKET_HAND_R] = !showEquip[BONE_SOCKET_HAND_R] }
    if IsKeyPressed(.three) { showEquip[BONE_SOCKET_HAND_L] = !showEquip[BONE_SOCKET_HAND_L] }

    // Update model animation
    let anim: ModelAnimation = modelAnimations[animIndex]
    animCurrentFrame = (animCurrentFrame + 1)%Int(anim.keyframeCount)
    UpdateModelAnimation(characterModel, anim, Float(animCurrentFrame))
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)
            // Draw character
            let characterRotate: Quaternion = QuaternionFromAxisAngle(Vector3(x: 0.0, y: 1.0, z: 0.0), Float(angle)*DEG2RAD)
            characterModel.transform = MatrixMultiply(QuaternionToMatrix(characterRotate), MatrixTranslate(position.x, position.y, position.z))
            UpdateModelAnimation(characterModel, anim, Float(animCurrentFrame))
            DrawMesh(characterModel.meshes[0], characterModel.materials[1], characterModel.transform)

            // Draw equipments (hat, sword, shield)
            for i in 0..<BONE_SOCKETS {
                if !showEquip[i] { continue }

                // C points at the pose's Transform; reading a copy works the same, since it's not changed
                // A keyframe's pose is a C pointer, so Swift sees it as optional; raylib loads one per keyframe
                let transform: Transform = anim.keyframePoses[animCurrentFrame]![boneSocketIndex[i]]
                let inRotation: Quaternion = characterModel.skeleton.bindPose[boneSocketIndex[i]].rotation
                let outRotation: Quaternion = transform.rotation

                // Calculate socket rotation (angle between bone in initial pose and same bone in current animation frame)
                let rotate: Quaternion = QuaternionMultiply(outRotation, QuaternionInvert(inRotation))
                var matrixTransform: Matrix = QuaternionToMatrix(rotate)
                // Translate socket to its position in the current animation
                matrixTransform = MatrixMultiply(matrixTransform, MatrixTranslate(transform.translation.x, transform.translation.y, transform.translation.z))
                // Transform the socket using the transform of the character (angle and translate)
                matrixTransform = MatrixMultiply(matrixTransform, characterModel.transform)

                // Draw mesh at socket position with socket angle rotation
                DrawMesh(equipModel[i].meshes[0], equipModel[i].materials[1], matrixTransform)
            }

            DrawGrid(10, 1.0)
        EndMode3D()

        DrawText("Use the T/G to switch animation", 10, 10, 20, .gray)
        DrawText("Use the F/H to rotate character left/right", 10, 35, 20, .gray)
        DrawText("Use the 1,2,3 to toggle shown of hat, sword and shield", 10, 60, 20, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModelAnimations(modelAnimations, Int(animsCount))
UnloadModel(characterModel)  // Unload character model and meshes/material

// Unload equipment model and meshes/material
for i in 0..<BONE_SOCKETS { UnloadModel(equipModel[i]) }

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
