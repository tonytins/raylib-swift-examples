/*******************************************************************************************
*
*   raylib [shaders] example - texture outline
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   Example originally created with raylib 4.0, last time updated with raylib 4.0
*
*   Example contributed by Serenity Skiff (@GoldenThumbs) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Serenity Skiff (@GoldenThumbs) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_texture_outline.c.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - texture outline")

let texture: Texture2D = LoadTexture(resourcePath("fudesumi.png"))

let shdrOutline: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/outline.fs"))

var outlineSize: Float = 2.0
let outlineColor: [Float] = [1.0, 0.0, 0.0, 1.0]  // Normalized RED color
let textureSize: [Float] = [Float(texture.width), Float(texture.height)]

// Get shader locations
let outlineSizeLoc: Int = GetShaderLocation(shdrOutline, "outlineSize")
let outlineColorLoc: Int = GetShaderLocation(shdrOutline, "outlineColor")
let textureSizeLoc: Int = GetShaderLocation(shdrOutline, "textureSize")

// Set shader values (they can be changed later)
SetShaderValue(shdrOutline, outlineSizeLoc, &outlineSize, .float)
SetShaderValue(shdrOutline, outlineColorLoc, outlineColor, .vec4)
SetShaderValue(shdrOutline, textureSizeLoc, textureSize, .vec2)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    outlineSize += GetMouseWheelMove()
    if outlineSize < 1.0 { outlineSize = 1.0 }

    SetShaderValue(shdrOutline, outlineSizeLoc, &outlineSize, .float)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginShaderMode(shdrOutline)

            DrawTexture(texture, GetScreenWidth()/2 - Int(texture.width)/2, -30, .white)

        EndShaderMode()

        DrawText("Shader-based\ntexture\noutline", 10, 10, 20, .gray)
        DrawText("Scroll mouse wheel to\nchange outline size", 10, 72, 20, .gray)
        DrawText("Outline size: \(Int(outlineSize)) px", 10, 120, 20, .maroon)

        DrawFPS(710, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)
UnloadShader(shdrOutline)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
