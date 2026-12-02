/*******************************************************************************************
*
*   raylib [shaders] example - eratosthenes sieve
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: Sieve of Eratosthenes, the earliest known (ancient Greek) prime number sieve
*
*       "Sift the twos and sift the threes,
*        The Sieve of Eratosthenes.
*        When the multiples sublime,
*        the numbers that are left are prime."
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3)
*
*   Example originally created with raylib 2.5, last time updated with raylib 4.0
*
*   Example contributed by ProfJski (@ProfJski) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 ProfJski (@ProfJski) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_eratosthenes_sieve.c.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - eratosthenes sieve")

let target: RenderTexture2D = LoadRenderTexture(screenWidth, screenHeight)

// Load Eratosthenes shader
// NOTE: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/eratosthenes.fs"))

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Nothing to do here, everything is happening in the shader
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginTextureMode(target)  // Enable drawing to texture
        ClearBackground(.black)  // Clear the render texture

        // Draw a rectangle in shader mode to be used as shader canvas
        // NOTE: Rectangle uses font white character texture coordinates,
        // so shader can not be applied here directly because input vertexTexCoord
        // do not represent full screen coordinates (space where want to apply shader)
        DrawRectangle(0, 0, GetScreenWidth(), GetScreenHeight(), .black)
    EndTextureMode()  // End drawing to texture (now we have a blank texture available for the shader)

    BeginDrawing()
        ClearBackground(.rayWhite)  // Clear screen background

        BeginShaderMode(shader)
            // NOTE: Render texture must be y-flipped due to default OpenGL coordinates (left-bottom)
            DrawTextureRec(target.texture, Rectangle(x: 0, y: 0, width: Float(target.texture.width), height: Float(-target.texture.height)), Vector2(x: 0.0, y: 0.0), .white)
        EndShaderMode()
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader
UnloadRenderTexture(target)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
