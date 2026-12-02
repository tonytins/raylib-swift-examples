/*******************************************************************************************
*
*   raylib [text] example - font spritefont
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   NOTE: Sprite fonts should be generated following this conventions:
*
*     - Characters must be ordered starting with character 32 (Space)
*     - Every character must be contained within the same Rectangle height
*     - Every character and every line must be separated by the same distance (margin/padding)
*     - Rectangles must be defined by a MAGENTA color background
*
*   Following those constraints, a font can be provided just by an image,
*   this is quite handy to avoid additional font descriptor files (like BMFonts use)
*
*   Example originally created with raylib 1.0, last time updated with raylib 1.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_font_spritefont.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/text folder.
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

InitWindow(screenWidth, screenHeight, "raylib [text] example - font spritefont")

let msg1 = "THIS IS A custom SPRITE FONT..."
let msg2 = "...and this is ANOTHER CUSTOM font..."
let msg3 = "...and a THIRD one! GREAT! :D"

// NOTE: Textures/Fonts MUST be loaded after Window initialization (OpenGL context is required)
let font1 = LoadFont(resourcePath("custom_mecha.png"))  // Font loading
let font2 = LoadFont(resourcePath("custom_alagard.png"))  // Font loading
let font3 = LoadFont(resourcePath("custom_jupiter_crash.png"))  // Font loading

let fontPosition1 = Vector2(x: Float(screenWidth)/2.0 - MeasureTextEx(font1, msg1, Float(font1.baseSize), -3).x/2,
                            y: Float(screenHeight)/2.0 - Float(font1.baseSize)/2.0 - 80.0)

let fontPosition2 = Vector2(x: Float(screenWidth)/2.0 - MeasureTextEx(font2, msg2, Float(font2.baseSize), -2.0).x/2.0,
                            y: Float(screenHeight)/2.0 - Float(font2.baseSize)/2.0 - 10.0)

let fontPosition3 = Vector2(x: Float(screenWidth)/2.0 - MeasureTextEx(font3, msg3, Float(font3.baseSize), 2.0).x/2.0,
                            y: Float(screenHeight)/2.0 - Float(font3.baseSize)/2.0 + 50.0)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // TODO: Update variables here...
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTextEx(font1, msg1, fontPosition1, Float(font1.baseSize), -3, .white)
        DrawTextEx(font2, msg2, fontPosition2, Float(font2.baseSize), -2, .white)
        DrawTextEx(font3, msg3, fontPosition3, Float(font3.baseSize), 2, .white)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(font1)  // Font unloading
UnloadFont(font2)  // Font unloading
UnloadFont(font3)  // Font unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
