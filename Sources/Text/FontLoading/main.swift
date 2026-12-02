/*******************************************************************************************
*
*   raylib [text] example - font loading
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   NOTE: raylib can load fonts from multiple input file formats:
*
*     - TTF/OTF > Sprite font atlas is generated on loading, user can configure
*                 some of the generation parameters (size, characters to include)
*     - BMFonts > Angel code font fileformat, sprite font image must be provided
*                 together with the .fnt file, font generation can not be configured
*     - XNA Spritefont > Sprite font image, following XNA Spritefont conventions,
*                 Characters in image must follow some spacing and order rules
*
*   Example originally created with raylib 1.4, last time updated with raylib 3.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2016-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_font_loading.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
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

InitWindow(screenWidth, screenHeight, "raylib [text] example - font loading")

// Define characters to draw
// NOTE: raylib supports UTF-8 encoding, following list is actually codified as UTF8 internally
let msg = "!#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHI\nJKLMNOPQRSTUVWXYZ[]^_`abcdefghijklmn\nopqrstuvwxyz{|}~¿ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓ\nÔÕÖ×ØÙÚÛÜÝÞßàáâãäåæçèéêëìíîïðñòóôõö÷\nøùúûüýþÿ"

// NOTE: Textures/Fonts MUST be loaded after Window initialization (OpenGL context is required)

// BMFont (AngelCode) : Font data and image atlas have been generated using external program
let fontBm = LoadFont(resourcePath("pixantiqua.fnt"))  // Requires "resources/pixantiqua.png"

// TTF font : Font data and atlas are generated directly from TTF
// NOTE: We define a font base size of 32 pixels tall and up-to 250 characters
// raylib-swift's Int overload takes a non-optional codepoints pointer, so passing nil
// (C's 0, meaning the default characters) calls raylib's Int32 version.
let fontTtf = LoadFontEx(resourcePath("pixantiqua.ttf"), 32, nil, 250)

SetTextLineSpacing(16)  // Set line spacing for multiline text (when line breaks are included '\n')

var useTtf = false

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyDown(.space) { useTtf = true }
    else { useTtf = false }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("Hold SPACE to use TTF generated font", 20, 20, 20, .lightGray)

        if !useTtf {
            DrawTextEx(fontBm, msg, Vector2(x: 20.0, y: 100.0), Float(fontBm.baseSize), 2, .maroon)
            DrawText("Using BMFont (Angelcode) imported", 20, GetScreenHeight() - 30, 20, .gray)
        } else {
            DrawTextEx(fontTtf, msg, Vector2(x: 20.0, y: 100.0), Float(fontTtf.baseSize), 2, .lime)
            DrawText("Using TTF font generated", 20, GetScreenHeight() - 30, 20, .gray)
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(fontBm)  // AngelCode Font unloading
UnloadFont(fontTtf)  // TTF Font unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
