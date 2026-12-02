/*******************************************************************************************
*
*   raylib [shaders] example - shapes textures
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
*   Example originally created with raylib 1.7, last time updated with raylib 3.7
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_shapes_textures.c.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - shapes textures")

let fudesumi: Texture2D = LoadTexture(resourcePath("fudesumi.png"))

// Load shader to be used on some parts drawing
// NOTE 1: Using GLSL 330 shader version, on OpenGL ES 2.0 use GLSL 100 shader version
// NOTE 2: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/grayscale.fs"))

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // TODO: Update your variables here
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Start drawing with default shader

        DrawText("USING DEFAULT SHADER", 20, 40, 10, .red)

        DrawCircle(80, 120, 35, .darkBlue)
        DrawCircleGradient(Vector2(x: 80.0, y: 220.0), 60, .green, .skyBlue)
        DrawCircleLines(80, 340, 80, .darkBlue)

        // Activate our custom shader to be applied on next shapes/textures drawings
        BeginShaderMode(shader)

            DrawText("USING CUSTOM SHADER", 190, 40, 10, .red)

            DrawRectangle(250 - 60, 90, 120, 60, .red)
            DrawRectangleGradientH(250 - 90, 170, 180, 130, .maroon, .gold)
            DrawRectangleLines(250 - 40, 320, 80, 60, .orange)

        // Activate our default shader for next drawings
        EndShaderMode()

        DrawText("USING DEFAULT SHADER", 370, 40, 10, .red)

        DrawTriangle(Vector2(x: 430, y: 80), Vector2(x: 430 - 60, y: 150), Vector2(x: 430 + 60, y: 150), .violet)

        DrawTriangleLines(Vector2(x: 430, y: 160), Vector2(x: 430 - 20, y: 230), Vector2(x: 430 + 20, y: 230), .darkBlue)

        DrawPoly(Vector2(x: 430, y: 320), 6, 80, 0, .brown)

        // Activate our custom shader to be applied on next shapes/textures drawings
        BeginShaderMode(shader)

            DrawTexture(fudesumi, 500, -30, .white)  // Using custom shader

        // Activate our default shader for next drawings
        EndShaderMode()

        DrawText("(c) Fudesumi sprite by Eiden Marsal", 380, screenHeight - 20, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader
UnloadTexture(fudesumi)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
