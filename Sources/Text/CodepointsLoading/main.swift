/*******************************************************************************************
*
*   raylib [text] example - codepoints loading
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 4.2, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2022-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_codepoints_loading.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; duplicates are removed into
*   a new array instead of shifted out in place.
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

// Text to be displayed, must be UTF-8 (save this code file as UTF-8)
// NOTE: It can contain all the required text for the game,
// this text will be scanned to get all the required codepoints
// C walks this text with a char pointer; here it's an array of the UTF-8 bytes with a
// terminator, and an index into it.
let text = "いろはにほへと　ちりぬるを\nわかよたれそ　つねならむ\nうゐのおくやま　けふこえて\nあさきゆめみし　ゑひもせす"
let textBytes = Array(text.utf8CString)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - codepoints loading")

// Convert each utf-8 character into its
// corresponding codepoint in the font file
var codepointCount: Int32 = 0
guard let codepoints = LoadCodepoints(text, &codepointCount) else { fatalError("LoadCodepoints() failed") }

// Removed duplicate codepoints to generate smaller font atlas
let codepointsNoDups = CodepointRemoveDuplicates(Array(UnsafeBufferPointer(start: codepoints, count: Int(codepointCount))))
UnloadCodepoints(codepoints)

// Load font containing all the provided codepoint glyphs
// A texture font atlas is automatically generated
let font = LoadFontEx(resourcePath("DotGothic16-Regular.ttf"), 36, codepointsNoDups, codepointsNoDups.count)

// Set bilinear scale filter for better font scaling
SetTextureFilter(font.texture, .bilinear)

SetTextLineSpacing(20)  // Set line spacing for multiline text (when line breaks are included '\n')

// C frees codepointsNoDups here; the Swift array frees itself

var showFontAtlas = false

var codepointSize: Int32 = 0
var ptr = 0  // Index into textBytes, where C keeps a char pointer

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.space) { showFontAtlas = !showFontAtlas }

    // Testing code: getting next and previous codepoints on provided text
    if IsKeyPressed(.right) {
        // Get next codepoint in string and move pointer
        _ = textBytes.withUnsafeBufferPointer { GetCodepointNext($0.baseAddress! + ptr, &codepointSize) }
        ptr += Int(codepointSize)
    } else if IsKeyPressed(.left) {
        // Get previous codepoint in string and move pointer
        _ = textBytes.withUnsafeBufferPointer { GetCodepointPrevious($0.baseAddress! + ptr, &codepointSize) }
        ptr -= Int(codepointSize)
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawRectangle(0, 0, GetScreenWidth(), 70, .black)
        DrawText("Total codepoints contained in provided text: \(codepointCount)", 10, 10, 20, .green)
        DrawText("Total codepoints required for font atlas (duplicates excluded): \(codepointsNoDups.count)", 10, 40, 20, .green)

        if showFontAtlas {
            // Draw generated font texture atlas containing provided codepoints
            DrawTexture(font.texture, 150, 100, .black)
            DrawRectangleLines(150, 100, Int(font.texture.width), Int(font.texture.height), .black)
        } else {
            // Draw provided text with loaded font, containing all required codepoint glyphs
            DrawTextEx(font, text, Vector2(x: 160, y: 110), 48, 5, .black)
        }

        DrawText("Press SPACE to toggle font atlas view!", 10, GetScreenHeight() - 30, 20, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(font)  // Unload font

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Remove codepoint duplicates if requested
// WARNING: This process could be a bit slow if there text to process is very long
// C copies into a calloc'd array and shifts the rest down over each duplicate, returning
// the count through a pointer. Swift returns a new array without the duplicates, in order.
func CodepointRemoveDuplicates(_ codepoints: [Int32]) -> [Int32] {
    var codepointsNoDups: [Int32] = []

    for codepoint in codepoints where !codepointsNoDups.contains(codepoint) {
        codepointsNoDups.append(codepoint)
    }

    return codepointsNoDups
}
