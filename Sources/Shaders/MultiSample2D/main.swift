/*******************************************************************************************
*
*   raylib [shaders] example - multi sample2d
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
*   Example originally created with raylib 3.5, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2020-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_multi_sample2d.c.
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

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - multi sample2d")

let imRed: Image = GenImageColor(800, 450, Color(r: 255, g: 0, b: 0, a: 255))
let texRed: Texture = LoadTextureFromImage(imRed)
UnloadImage(imRed)

let imBlue: Image = GenImageColor(800, 450, Color(r: 0, g: 0, b: 255, a: 255))
let texBlue: Texture = LoadTextureFromImage(imBlue)
UnloadImage(imBlue)

let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/color_mix.fs"))

// Get an additional sampler2D location to be enabled on drawing
let texBlueLoc: Int = GetShaderLocation(shader, "texture1")

// Get shader uniform for divider
let dividerLoc: Int = GetShaderLocation(shader, "divider")
var dividerValue: Float = 0.5

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyDown(.right) { dividerValue += 0.01 }
    else if IsKeyDown(.left) { dividerValue -= 0.01 }

    if dividerValue < 0.0 { dividerValue = 0.0 }
    else if dividerValue > 1.0 { dividerValue = 1.0 }

    SetShaderValue(shader, dividerLoc, &dividerValue, .float)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginShaderMode(shader)

            // WARNING: Additional textures (sampler2D) are enabled for ALL draw calls in the batch,
            // but EndShaderMode() forces batch drawing and resets active textures, this way
            // other textures (sampler2D) can be activated on consequent drawings (if required)
            // The downside of this approach is that SetShaderValue() must be called inside the loop,
            // to be set again after every EndShaderMode() reset
            SetShaderValueTexture(shader, texBlueLoc, texBlue)

            // We are drawing texRed using default [sampler2D texture0] but
            // an additional texture units is enabled for texBlue [sampler2D texture1]
            DrawTexture(texRed, 0, 0, .white)

        EndShaderMode()  // Texture sampler2D is reseted, needs to be set again for next frame

        DrawText("Use KEY_LEFT/KEY_RIGHT to move texture mixing in shader!", 80, GetScreenHeight() - 40, 20, .rayWhite)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader
UnloadTexture(texRed)  // Unload texture
UnloadTexture(texBlue)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
