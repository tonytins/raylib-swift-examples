/*******************************************************************************************
*
*   raylib [shaders] example - texture tiling
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example demonstrates how to tile a texture on a 3D model using raylib
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by Luis Almeida (@luis605) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 Luis Almeida (@luis605)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_texture_tiling.c.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - texture tiling")

// Define the camera to look into our 3d world
var camera = Camera3D()
camera.position = Vector3(x: 4.0, y: 4.0, z: 4.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.5, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load a cube model
let cube: Mesh = GenMeshCube(1.0, 1.0, 1.0)
let model: Model = LoadModelFromMesh(cube)

// Load a texture and assign to cube model
let texture: Texture2D = LoadTexture(resourcePath("cubicmap_atlas.png"))
model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture

// Set the texture tiling using a shader
let tiling: [Float] = [3.0, 3.0]
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/tiling.fs"))
SetTextureWrap(texture, .repeat)
SetShaderValue(shader, GetShaderLocation(shader, "tiling"), tiling, .vec2)
model.materials[0].shader = shader

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .free)

    // C passes the character 'Z', which is KEY_Z's value
    if IsKeyPressed(.z) { camera.target = Vector3(x: 0.0, y: 0.5, z: 0.0) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            BeginShaderMode(shader)
                DrawModel(model, Vector3(x: 0.0, y: 0.0, z: 0.0), 2.0, .white)
            EndShaderMode()

            DrawGrid(10, 1.0)

        EndMode3D()

        DrawText("Use mouse to rotate the camera", 10, 10, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(model)  // Unload model
UnloadShader(shader)  // Unload shader
UnloadTexture(texture)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
