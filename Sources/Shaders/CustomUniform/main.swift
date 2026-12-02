/*******************************************************************************************
*
*   raylib [shaders] example - custom uniform
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3), to test this example
*         on OpenGL ES 2.0 platforms (Android, Raspberry Pi, HTML5), use #version 100 shaders
*         raylib comes with shaders ready for both versions, check raylib/shaders install folder
*
*   Example originally created with raylib 1.3, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_custom_uniform.c.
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

SetConfigFlags(.msaa4xHint)  // Enable Multi Sampling Anti Aliasing 4x (if available)

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - custom uniform")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 8.0, y: 8.0, z: 8.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 1.5, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

let model: Model = LoadModel(resourcePath("models/barracks.obj"))  // Load OBJ model
let texture: Texture2D = LoadTexture(resourcePath("models/barracks_diffuse.png"))  // Load model texture (diffuse map)
model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set model diffuse texture

let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position

// Load postprocessing shader
// NOTE: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/swirl.fs"))

// Get variable (uniform) location on the shader to connect with the program
// NOTE: If uniform variable could not be found in the shader, function returns -1
let swirlCenterLoc: Int = GetShaderLocation(shader, "center")

var swirlCenter: [Float] = [Float(screenWidth)/2, Float(screenHeight)/2]

// Create a RenderTexture2D to be used for render to texture
let target: RenderTexture2D = LoadRenderTexture(screenWidth, screenHeight)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    let mousePosition: Vector2 = GetMousePosition()

    swirlCenter[0] = mousePosition.x
    swirlCenter[1] = Float(screenHeight) - mousePosition.y

    // Send new value to the shader to be used on drawing
    SetShaderValue(shader, swirlCenterLoc, swirlCenter, .vec2)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginTextureMode(target)  // Enable drawing to texture
        ClearBackground(.rayWhite)  // Clear texture background

        BeginMode3D(camera)  // Begin 3d mode drawing
            DrawModel(model, position, 0.5, .white)  // Draw 3d model with texture
            DrawGrid(10, 1.0)  // Draw a grid
        EndMode3D()  // End 3d mode drawing, returns to orthographic 2d mode

        DrawText("TEXT DRAWN IN RENDER TEXTURE", 200, 10, 30, .red)
    EndTextureMode()  // End drawing to texture (now we have a texture available for next passes)

    BeginDrawing()
        ClearBackground(.rayWhite)  // Clear screen background

        // Enable shader using the custom uniform
        BeginShaderMode(shader)
            // NOTE: Render texture must be y-flipped due to default OpenGL coordinates (left-bottom)
            DrawTextureRec(target.texture, Rectangle(x: 0, y: 0, width: Float(target.texture.width), height: Float(-target.texture.height)), Vector2(x: 0, y: 0), .white)
        EndShaderMode()

        // Draw some 2d text over drawn texture
        DrawText("(c) Barracks 3D model by Alberto Cano", screenWidth - 220, screenHeight - 20, 10, .gray)
        DrawFPS(10, 10)
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader
UnloadTexture(texture)  // Unload texture
UnloadModel(model)  // Unload model
UnloadRenderTexture(target)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
