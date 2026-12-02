/*******************************************************************************************
*
*   raylib [shaders] example - texture waves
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
*   Example originally created with raylib 2.5, last time updated with raylib 3.7
*
*   Example contributed by Anata (@anatagawa) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Anata (@anatagawa) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_texture_waves.c.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - texture waves")

// Load texture texture to apply shaders
let texture: Texture2D = LoadTexture(resourcePath("space.png"))

// Load shader and setup location points and values
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/wave.fs"))

let secondsLoc: Int = GetShaderLocation(shader, "seconds")
let freqXLoc: Int = GetShaderLocation(shader, "freqX")
let freqYLoc: Int = GetShaderLocation(shader, "freqY")
let ampXLoc: Int = GetShaderLocation(shader, "ampX")
let ampYLoc: Int = GetShaderLocation(shader, "ampY")
let speedXLoc: Int = GetShaderLocation(shader, "speedX")
let speedYLoc: Int = GetShaderLocation(shader, "speedY")

// Shader uniform values that can be updated at any time
var freqX: Float = 25.0
var freqY: Float = 25.0
var ampX: Float = 5.0
var ampY: Float = 5.0
var speedX: Float = 8.0
var speedY: Float = 8.0
let screenSize: [Float] = [Float(GetScreenWidth()), Float(GetScreenHeight())]
SetShaderValue(shader, GetShaderLocation(shader, "size"), screenSize, .vec2)
SetShaderValue(shader, freqXLoc, &freqX, .float)
SetShaderValue(shader, freqYLoc, &freqY, .float)
SetShaderValue(shader, ampXLoc, &ampX, .float)
SetShaderValue(shader, ampYLoc, &ampY, .float)
SetShaderValue(shader, speedXLoc, &speedX, .float)
SetShaderValue(shader, speedYLoc, &speedY, .float)

var seconds: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
// -------------------------------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    seconds += GetFrameTime()

    SetShaderValue(shader, secondsLoc, &seconds, .float)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginShaderMode(shader)

            DrawTexture(texture, 0, 0, .white)
            DrawTexture(texture, Int(texture.width), 0, .white)

        EndShaderMode()

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader
UnloadTexture(texture)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
