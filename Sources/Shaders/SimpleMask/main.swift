/*******************************************************************************************
*
*   raylib [shaders] example - simple mask
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.7
*
*   Example contributed by Chris Camacho (@chriscamacho) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Chris Camacho (@chriscamacho) and Ramon Santamaria (@raysan5)
*
********************************************************************************************
*
*   After a model is loaded it has a default material, this material can be
*   modified in place rather than creating one from scratch...
*   While all of the maps have particular names, they can be used for any purpose
*   except for three maps that are applied as cubic maps (see below)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_simple_mask.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shaders are included.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/shaders folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shaders are copied.
let GLSL_VERSION = 330

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - simple mask")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 0.0, y: 1.0, z: 2.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Define our three models to show the shader on
let torus: Mesh = GenMeshTorus(0.3, 1, 16, 32)
var model1: Model = LoadModelFromMesh(torus)

let cube: Mesh = GenMeshCube(0.8,0.8,0.8)
let model2: Model = LoadModelFromMesh(cube)

// Generate model to be shaded just to see the gaps in the other two
let sphere: Mesh = GenMeshSphere(1, 16, 16)
let model3: Model = LoadModelFromMesh(sphere)

// Load the shader
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/mask.fs"))

// Load and apply the diffuse texture (colour map)
let texDiffuse: Texture = LoadTexture(resourcePath("plasma.png"))
model1.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texDiffuse
model2.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texDiffuse

// Using MATERIAL_MAP_EMISSION as a spare slot to use for 2nd texture
// NOTE: Don't use MATERIAL_MAP_IRRADIANCE, MATERIAL_MAP_PREFILTER or  MATERIAL_MAP_CUBEMAP as they are bound as cube maps
let texMask: Texture = LoadTexture(resourcePath("mask.png"))
model1.materials[0].maps[Int(MaterialMapIndex.emission.rawValue)].texture = texMask
model2.materials[0].maps[Int(MaterialMapIndex.emission.rawValue)].texture = texMask
shader.locs[Int(ShaderLocationIndex.mapEmission.rawValue)] = Int32(GetShaderLocation(shader, "mask"))

// Frame is incremented each frame to animate the shader
let shaderFrame: Int = GetShaderLocation(shader, "frame")

// Apply the shader to the two models
model1.materials[0].shader = shader
model2.materials[0].shader = shader

// Sent to the shader as an int uniform, so it's an Int32
var framesCounter: Int32 = 0
var rotation = Vector3()  // Model rotation angles

DisableCursor()  // Limit cursor to relative movement inside the window
SetTargetFPS(60)  // Set  to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .firstPerson)

    framesCounter += 1
    rotation.x += 0.01
    rotation.y += 0.005
    rotation.z -= 0.0025

    // Send frames counter to shader for animation
    SetShaderValue(shader, shaderFrame, &framesCounter, .int)

    // Rotate one of the models
    model1.transform = MatrixRotateXYZ(rotation)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.darkBlue)

        BeginMode3D(camera)

            DrawModel(model1, Vector3(x: 0.5, y: 0.0, z: 0.0), 1, .white)
            DrawModelEx(model2, Vector3(x: -0.5, y: 0.0, z: 0.0), Vector3(x: 1.0, y: 1.0, z: 0.0), 50, Vector3(x: 1.0, y: 1.0, z: 1.0), .white)
            DrawModel(model3, Vector3(x: 0.0, y: 0.0, z: -1.5), 1, .white)
            DrawGrid(10, 1.0)  // Draw a grid

        EndMode3D()

        DrawRectangle(16, 698, MeasureText("Frame: \(framesCounter)", 20) + 8, 42, .blue)
        DrawText("Frame: \(framesCounter)", 20, 700, 20, .white)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(model1)
UnloadModel(model2)
UnloadModel(model3)

UnloadTexture(texDiffuse)  // Unload default diffuse texture
UnloadTexture(texMask)  // Unload texture mask

UnloadShader(shader)  // Unload shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
