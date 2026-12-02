/*******************************************************************************************
*
*   raylib [models] example - animation blend custom
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 6.0
*
*   Example contributed by dmitrii-brand (@dmitrii-brand) and reviewed by Ramon Santamaria (@raysan5)
*
*   DETAILS: Example demonstrates per-bone animation blending, allowing smooth transitions
*   between two animations by interpolating bone transforms. This is useful for:
*    - Blending movement animations (walk/run) with action animations (jump/attack)
*    - Creating smooth animation transitions
*    - Layering animations (e.g., upper body attack while lower body walks)
*
*   WARNING: GPU skinning must be enabled in raylib with a compilation flag,
*   if not enabled, CPU skinning will be used instead
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2026 dmitrii-brand (@dmitrii-brand)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_animation_blend_custom.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory; only the desktop
*   (GLSL 330) shaders are included.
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

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shaders are copied.
let GLSL_VERSION = 330

// A ModelAnimation's or bone's name is a C char[32], which Swift imports as a tuple of 32 CChars
func NameString<T>(_ name: T) -> String {
    withUnsafeBytes(of: name) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - animation blend custom")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 4.0, y: 4.0, z: 4.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load gltf model
let model: Model = LoadModel(resourcePath("models/gltf/greenman.glb"))
let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position

// Load skinning shader
// WARNING: GPU skinning must be enabled in raylib with a compilation flag,
// if not enabled, CPU skinning will be used instead
let skinningShader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/skinning.vs"),
                                        resourcePath("shaders/glsl\(GLSL_VERSION)/skinning.fs"))
model.materials[1].shader = skinningShader

// Load gltf model animations
// LoadModelAnimations writes the count through an int pointer, so it's an Int32
var animCount: Int32 = 0
guard let anims = LoadModelAnimations(resourcePath("models/gltf/greenman.glb"), &animCount), animCount > 0 else {
    fatalError("Couldn't load animations from models/gltf/greenman.glb")
}

// Use specific animation indices: 2-walk/move, 3-attack
var animIndex0 = 2  // Walk/Move animation (index 2)
var animIndex1 = 3  // Attack animation (index 3)
var animCurrentFrame0 = 0
var animCurrentFrame1 = 0

// Validate indices
if animIndex0 >= Int(animCount) { animIndex0 = 0 }
if animIndex1 >= Int(animCount) { animIndex1 = (animCount > 1) ? 1 : 0 }

var upperBodyBlend = true  // Toggle: true = upper/lower body blending, false = uniform blending (50/50)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Toggle upper/lower body blending mode (SPACE key)
    if IsKeyPressed(.space) { upperBodyBlend = !upperBodyBlend }

    // Update animation frames
    let anim0: ModelAnimation = anims[animIndex0]
    let anim1: ModelAnimation = anims[animIndex1]

    animCurrentFrame0 = (animCurrentFrame0 + 1)%Int(anim0.keyframeCount)
    animCurrentFrame1 = (animCurrentFrame1 + 1)%Int(anim1.keyframeCount)

    // Blend the two animations
    // When upperBodyBlend is ON: upper body = attack (1.0), lower body = walk (0.0)
    // When upperBodyBlend is OFF: uniform blend at 0.5 (50% walk, 50% attack)
    let blendFactor: Float = (upperBodyBlend ? 1.0 : 0.5)
    UpdateModelAnimationBones(model, anim0, animCurrentFrame0, anim1, animCurrentFrame1, blendFactor, upperBodyBlend)

    // raylib provided animation blending function
    //UpdateModelAnimationEx(model, anim0, (float)animCurrentFrame0,
    //    anim1, (float)animCurrentFrame1, blendFactor);
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawModel(model, position, 1.0, .white)

            DrawGrid(10, 1.0)

        EndMode3D()

        // Draw UI
        DrawText("ANIM 0: \(NameString(anim0.name))", 10, 10, 20, .gray)
        DrawText("ANIM 1: \(NameString(anim1.name))", 10, 40, 20, .gray)
        DrawText("[SPACE] Toggle blending mode: \(upperBodyBlend ? "Upper/Lower Body Blending" : "Uniform Blending")",
            10, GetScreenHeight() - 30, 20, .darkGray)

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

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Check if a bone is part of upper body (for selective blending)
func IsUpperBodyBone(_ boneName: String) -> Bool {
    // Common upper body bone names (adjust based on your model)
    let upperBodyBones: Set<String> = [
        "spine", "spine1", "spine2", "chest", "upperChest", "neck", "head",
        "shoulder", "shoulder_L", "shoulder_R",
        "upperArm", "upperArm_L", "upperArm_R",
        "lowerArm", "lowerArm_L", "lowerArm_R",
        "hand", "hand_L", "hand_R",
        "clavicle", "clavicle_L", "clavicle_R",
    ]
    if upperBodyBones.contains(boneName) { return true }

    // Check if bone name contains upper body keywords
    let keywords = ["spine", "chest", "neck", "head", "shoulder", "arm", "hand", "clavicle"]
    if keywords.contains(where: { boneName.contains($0) }) { return true }

    return false
}

// Blend two animations per-bone with selective upper/lower body blending
// C takes the model and animations by pointer; Swift takes copies, since everything this
// writes (bone matrices, vertex buffers) is reached through the model's own pointers
func UpdateModelAnimationBones(_ model: Model, _ anim0: ModelAnimation, _ frame0: Int,
                               _ anim1: ModelAnimation, _ frame1: Int, _ blend: Float, _ upperBodyBlend: Bool) {
    // Validate inputs
    guard (anim0.boneCount != 0) && (anim0.keyframePoses != nil) &&
          (anim1.boneCount != 0) && (anim1.keyframePoses != nil) &&
          (model.skeleton.boneCount != 0) && (model.skeleton.bindPose != nil) else { return }

    // Clamp blend factor to [0, 1]
    let blend = min(1.0, max(0.0, blend))

    // Ensure frame indices are valid
    var frame0 = frame0, frame1 = frame1
    if frame0 >= Int(anim0.keyframeCount) { frame0 = Int(anim0.keyframeCount) - 1 }
    if frame1 >= Int(anim1.keyframeCount) { frame1 = Int(anim1.keyframeCount) - 1 }
    if frame0 < 0 { frame0 = 0 }
    if frame1 < 0 { frame1 = 0 }

    // Get bone count (use minimum of all to be safe)
    let boneCount = Int(min(model.skeleton.boneCount, anim0.boneCount, anim1.boneCount))

    // Blend each bone
    for boneIndex in 0..<boneCount {
        // Determine blend factor for this bone
        var boneBlendFactor = blend

        // If upper body blending is enabled, use different blend factors for upper vs lower body
        if upperBodyBlend {
            let isUpperBody = IsUpperBodyBone(NameString(model.skeleton.bones[boneIndex].name))

            // Upper body: use anim1 (attack), Lower body: use anim0 (walk)
            // blend = 0.0 means full anim0 (walk), 1.0 means full anim1 (attack)
            if isUpperBody { boneBlendFactor = blend }  // Upper body: blend towards anim1 (attack)
            else { boneBlendFactor = 1.0 - blend }  // Lower body: blend towards anim0 (walk) - invert the blend
        }

        // Get transforms from both animations
        // Each keyframe's pose is a C pointer, so Swift sees it as optional; raylib loads one per keyframe
        let bindTransform: Transform = model.skeleton.bindPose[boneIndex]
        let animTransform0: Transform = anim0.keyframePoses[frame0]![boneIndex]
        let animTransform1: Transform = anim1.keyframePoses[frame1]![boneIndex]

        // Blend the transforms
        var blended = Transform()
        blended.translation = Vector3Lerp(animTransform0.translation, animTransform1.translation, boneBlendFactor)
        blended.rotation = QuaternionSlerp(animTransform0.rotation, animTransform1.rotation, boneBlendFactor)
        blended.scale = Vector3Lerp(animTransform0.scale, animTransform1.scale, boneBlendFactor)

        // Convert bind pose to matrix
        let bindMatrix: Matrix = MatrixMultiply(MatrixMultiply(
            MatrixScale(bindTransform.scale.x, bindTransform.scale.y, bindTransform.scale.z),
            QuaternionToMatrix(bindTransform.rotation)),
            MatrixTranslate(bindTransform.translation.x, bindTransform.translation.y, bindTransform.translation.z))

        // Convert blended transform to matrix
        let blendedMatrix: Matrix = MatrixMultiply(MatrixMultiply(
            MatrixScale(blended.scale.x, blended.scale.y, blended.scale.z),
            QuaternionToMatrix(blended.rotation)),
            MatrixTranslate(blended.translation.x, blended.translation.y, blended.translation.z))

        // Calculate final bone matrix (similar to UpdateModelAnimationBones)
        model.boneMatrices[boneIndex] = MatrixMultiply(MatrixInvert(bindMatrix), blendedMatrix)
    }

    // CPU skinning, updates CPU buffers and uploads them to GPU (if available)
    // NOTE: Fallback in case GPU skinning is not supported or enabled
    for m in 0..<Int(model.meshCount) {
        let mesh: Mesh = model.meshes[m]
        let vertexValuesCount = Int(mesh.vertexCount)*3

        var boneCounter = 0
        var bufferUpdateRequired = false  // Flag to check when anim vertex information is updated

        // Skip if missing bone data or missing anim buffers initialization
        guard let boneWeights = mesh.boneWeights, let boneIndices = mesh.boneIndices,
              let animVertices = mesh.animVertices, let animNormals = mesh.animNormals else { continue }

        for vCounter in stride(from: 0, to: vertexValuesCount, by: 3) {
            animVertices[vCounter] = 0
            animVertices[vCounter + 1] = 0
            animVertices[vCounter + 2] = 0
            animNormals[vCounter] = 0
            animNormals[vCounter + 1] = 0
            animNormals[vCounter + 2] = 0

            // Iterates over 4 bones per vertex
            for _ in 0..<4 {
                // C advances boneCounter in the for statement, so it runs even on continue
                defer { boneCounter += 1 }

                let boneWeight = boneWeights[boneCounter]
                let boneIndex = Int(boneIndices[boneCounter])

                // Early stop when no transformation will be applied
                if boneWeight == 0.0 { continue }
                var animVertex = Vector3(x: mesh.vertices[vCounter], y: mesh.vertices[vCounter + 1], z: mesh.vertices[vCounter + 2])
                animVertex = Vector3Transform(animVertex, model.boneMatrices[boneIndex])
                animVertices[vCounter] += animVertex.x*boneWeight
                animVertices[vCounter + 1] += animVertex.y*boneWeight
                animVertices[vCounter + 2] += animVertex.z*boneWeight
                bufferUpdateRequired = true

                // Normals processing
                // NOTE: We use meshes.baseNormals (default normal) to calculate meshes.normals (animated normals)
                if let normals = mesh.normals {
                    var animNormal = Vector3(x: normals[vCounter], y: normals[vCounter + 1], z: normals[vCounter + 2])
                    animNormal = Vector3Transform(animNormal, MatrixTranspose(MatrixInvert(model.boneMatrices[boneIndex])))
                    animNormals[vCounter] += animNormal.x*boneWeight
                    animNormals[vCounter + 1] += animNormal.y*boneWeight
                    animNormals[vCounter + 2] += animNormal.z*boneWeight
                }
            }
        }

        if bufferUpdateRequired {
            // Update GPU vertex buffers with updated data (position + normals)
            let dataSize = Int32(Int(mesh.vertexCount)*3*MemoryLayout<Float>.stride)
            rlUpdateVertexBuffer(mesh.vboId[Int(ShaderLocationIndex.vertexPosition.rawValue)], animVertices, dataSize, 0)
            if mesh.normals != nil { rlUpdateVertexBuffer(mesh.vboId[Int(ShaderLocationIndex.vertexNormal.rawValue)], animNormals, dataSize, 0) }
        }
    }
}
