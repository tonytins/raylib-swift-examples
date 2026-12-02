/*******************************************************************************************
*
*   raylib [shaders] example - texture rendering
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.0, last time updated with raylib 3.7
*
*   Example contributed by Michał Ciesielski (@ciessielski) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Michał Ciesielski (@ciessielski) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_texture_rendering.c.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - texture rendering")

let imBlank: Image = GenImageColor(1024, 1024, .blank)
let texture: Texture2D = LoadTextureFromImage(imBlank)  // Load blank texture to fill on shader
UnloadImage(imBlank)

// NOTE: Using GLSL 330 shader version, on OpenGL ES 2.0 use GLSL 100 shader version
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/cubes_panning.fs"))

var time: Float = 0.0
let timeLoc: Int = GetShaderLocation(shader, "uTime")
SetShaderValue(shader, timeLoc, &time, .float)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
// -------------------------------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    time = Float(GetTime())
    SetShaderValue(shader, timeLoc, &time, .float)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginShaderMode(shader)  // Enable our custom shader for next shapes/textures drawings
            DrawTexture(texture, 0, 0, .white)  // Drawing BLANK texture, all rendering magic happens on shader
        EndShaderMode()  // Disable our custom shader, return to default shader

        DrawText("BACKGROUND is PAINTED and ANIMATED on SHADER!", 10, 10, 20, .maroon)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)
UnloadTexture(texture)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
