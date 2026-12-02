/*******************************************************************************************
*
*   raylib [text] example - unicode ranges
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.6
*
*   Example contributed by Vadim Gunko (@GuvaCode) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Vadim Gunko (@GuvaCode) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_unicode_ranges.c.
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

InitWindow(screenWidth, screenHeight, "raylib [text] example - unicode ranges")

let fontPath = resourcePath("NotoSansTC-Regular.ttf")

// Load font with default Unicode range: Basic ASCII [32-127]
var font = LoadFont(fontPath)
SetTextureFilter(font.texture, .bilinear)

var unicodeRange = 0  // Track the ranges of codepoints added to font
var prevUnicodeRange = 0  // Previous Unicode range to avoid reloading every frame

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if unicodeRange != prevUnicodeRange {
        UnloadFont(font)

        // Load font with default Unicode range: Basic ASCII [32-127]
        font = LoadFont(fontPath)

        // Add required ranges to loaded font
        // C's cases fall through, so each range also adds the ones below it
        switch unicodeRange {
            /*
            case 5:
                // Unicode range: Devanari, Arabic, Hebrew
                // WARNING: Glyphs not available on provided font!
                AddCodepointRange(&font, fontPath, 0x900, 0x97f)  // Devanagari
                AddCodepointRange(&font, fontPath, 0x600, 0x6ff)  // Arabic
                AddCodepointRange(&font, fontPath, 0x5d0, 0x5ea)  // Hebrew
            */
            case 4:
                // Unicode range: CJK (Japanese and Chinese)
                // WARNING: Loading thousands of codepoints requires lot of time!
                // A better strategy is prefilter the required codepoints for the text
                // in the game and just load the required ones
                AddCodepointRange(&font, fontPath, 0x4e00, 0x9fff)
                AddCodepointRange(&font, fontPath, 0x3400, 0x4dbf)
                AddCodepointRange(&font, fontPath, 0x3000, 0x303f)
                AddCodepointRange(&font, fontPath, 0x3040, 0x309f)
                AddCodepointRange(&font, fontPath, 0x30A0, 0x30ff)
                AddCodepointRange(&font, fontPath, 0x31f0, 0x31ff)
                AddCodepointRange(&font, fontPath, 0xff00, 0xffef)
                AddCodepointRange(&font, fontPath, 0xac00, 0xd7af)
                AddCodepointRange(&font, fontPath, 0x1100, 0x11ff)
                fallthrough
            case 3:
                // Unicode range: Cyrillic
                AddCodepointRange(&font, fontPath, 0x400, 0x4ff)
                AddCodepointRange(&font, fontPath, 0x500, 0x52f)
                AddCodepointRange(&font, fontPath, 0x2de0, 0x2Dff)
                AddCodepointRange(&font, fontPath, 0xa640, 0xA69f)
                fallthrough
            case 2:
                // Unicode range: Greek
                AddCodepointRange(&font, fontPath, 0x370, 0x3ff)
                AddCodepointRange(&font, fontPath, 0x1f00, 0x1fff)
                fallthrough
            case 1:
                // Unicode range: European Languages
                AddCodepointRange(&font, fontPath, 0xc0, 0x17f)
                AddCodepointRange(&font, fontPath, 0x180, 0x24f)
                //AddCodepointRange(&font, fontPath, 0x1e00, 0x1eff)
                //AddCodepointRange(&font, fontPath, 0x2c60, 0x2c7f)
            default: break
        }

        prevUnicodeRange = unicodeRange
        SetTextureFilter(font.texture, .bilinear)  // Set font atlas scale filter
    }

    // KeyboardKey.zero is spelled out: a bare .zero could also be Int32.zero for raylib's
    // C IsKeyPressed(Int32), so Swift can't choose.
    if IsKeyPressed(KeyboardKey.zero) { unicodeRange = 0 }
    else if IsKeyPressed(.one) { unicodeRange = 1 }
    else if IsKeyPressed(.two) { unicodeRange = 2 }
    else if IsKeyPressed(.three) { unicodeRange = 3 }
    else if IsKeyPressed(.four) { unicodeRange = 4 }
    //else if IsKeyPressed(.five) { unicodeRange = 5 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("ADD CODEPOINTS: [1][2][3][4]", 20, 20, 20, .maroon)

        // Render test strings in different languages
        DrawTextEx(font, "> English: Hello World!", Vector2(x: 50, y: 70), 32, 1, .darkGray)  // English
        DrawTextEx(font, "> Español: Hola mundo!", Vector2(x: 50, y: 120), 32, 1, .darkGray)  // Spanish
        DrawTextEx(font, "> Ελληνικά: Γειά σου κόσμε!", Vector2(x: 50, y: 170), 32, 1, .darkGray)  // Greek
        DrawTextEx(font, "> Русский: Привет мир!", Vector2(x: 50, y: 220), 32, 0, .darkGray)  // Russian
        DrawTextEx(font, "> 中文: 你好世界!", Vector2(x: 50, y: 270), 32, 1, .darkGray)  // Chinese
        DrawTextEx(font, "> 日本語: こんにちは世界!", Vector2(x: 50, y: 320), 32, 1, .darkGray)  // Japanese
        //DrawTextEx(font, "देवनागरी: होला मुंडो!", Vector2(x: 50, y: 350), 32, 1, .darkGray)  // Devanagari (glyphs not available in font)

        // Draw font texture scaled to screen
        let atlasScale = 380.0/Float(font.texture.width)
        DrawRectangleRec(Rectangle(x: 400.0, y: 16.0, width: Float(font.texture.width)*atlasScale, height: Float(font.texture.height)*atlasScale), .black)
        DrawTexturePro(font.texture, Rectangle(x: 0, y: 0, width: Float(font.texture.width), height: Float(font.texture.height)),
            Rectangle(x: 400.0, y: 16.0, width: Float(font.texture.width)*atlasScale, height: Float(font.texture.height)*atlasScale), Vector2(x: 0, y: 0), 0.0, .white)
        DrawRectangleLines(400, 16, 380, 380, .red)

        DrawText(TextFormat("ATLAS SIZE: %ix%i px (x%02.2f)", font.texture.width, font.texture.height, atlasScale), 20, 380, 20, .blue)
        DrawText("CODEPOINTS GLYPHS LOADED: \(font.glyphCount)", 20, 410, 20, .lime)

        // Display font attribution
        DrawText("Font: Noto Sans TC. License: SIL Open Font License 1.1", screenWidth - 300, screenHeight - 20, 10, .gray)

        if prevUnicodeRange != unicodeRange {
            DrawRectangle(0, 0, screenWidth, screenHeight, Fade(.white, 0.8))
            DrawRectangle(0, 125, screenWidth, 200, .gray)
            DrawText("GENERATING FONT ATLAS...", 120, 210, 40, .black)
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(font)  // Unload font resource

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Add codepoint range to existing font
func AddCodepointRange(_ font: inout Font, _ fontPath: String, _ start: Int32, _ stop: Int32) {
    // TODO: Load glyphs from provided vector font (if available),
    // add them to existing font, regenerating font image and texture

    // Get current codepoint list
    var updatedCodepoints = (0..<Int(font.glyphCount)).map { font.glyphs[$0].value }

    // Add new codepoints to list (provided range)
    updatedCodepoints.append(contentsOf: start...stop)

    UnloadFont(font)
    font = LoadFontEx(fontPath, 32, updatedCodepoints, updatedCodepoints.count)
}
