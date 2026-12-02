/*******************************************************************************************
*
*   raylib [textures] example - image text
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.8, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_image_text.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/textures folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - image text")

var parrots: Image = LoadImage(resourcePath("parrots.png"))  // Load image in CPU memory (RAM)

// TTF Font loading with custom generation parameters
// nil codepoints (C's 0) calls raylib's Int32 version: raylib-swift's Int overload takes a
// non-optional pointer.
let font = LoadFontEx(resourcePath("KAISG.ttf"), 64, nil, 0)

// Draw over image using custom font
ImageDrawTextEx(&parrots, font, "[Parrots font drawing]", Vector2(x: 20.0, y: 20.0), Float(font.baseSize), 0.0, .red)

var texture: Texture2D = LoadTextureFromImage(parrots)  // Image converted to texture, uploaded to GPU memory (VRAM)
UnloadImage(parrots)  // Once image has been converted to texture and uploaded to VRAM, it can be unloaded from RAM

var position = Vector2(x: Float(screenWidth)/2 - Float(texture.width)/2, y: Float(screenHeight)/2 - Float(texture.height)/2 - 20)

var showFont = false

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyDown(.space) { showFont = true }
    else { showFont = false }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if !showFont {
            // Draw texture with text already drawn inside
            DrawTextureV(texture, position, .white)

            // Draw text directly using sprite font
            DrawTextEx(font, "[Parrots font drawing]", Vector2(x: position.x + 20, y: position.y + 20 + 280), Float(font.baseSize), 0.0, .white)
        } else { DrawTexture(font.texture, screenWidth/2 - Int(font.texture.width)/2, 50, .black) }

        DrawText("PRESS SPACE to SHOW FONT ATLAS USED", 290, 420, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Texture unloading

UnloadFont(font)  // Unload custom font

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
