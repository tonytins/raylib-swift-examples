/*******************************************************************************************
*
*   raylib [text] example - font sdf
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_font_sdf.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shader is included.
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

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shader is copied.
let GLSL_VERSION = 330

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - font sdf")

// NOTE: Textures/Fonts MUST be loaded after Window initialization (OpenGL context is required)

let msg = "Signed Distance Fields"

// Loading file to memory
var fileSize: Int32 = 0
guard let fileData = LoadFileData(resourcePath("anonymous_pro_bold.ttf"), &fileSize) else {
    fatalError("Couldn't read anonymous_pro_bold.ttf")
}

// The two fonts are built field by field, as in C. LoadFontData() takes raylib's Int32
// version here: its type is a C int (FONT_DEFAULT or FONT_SDF), and raylib-swift's Int
// overload takes non-optional codepoints, where C passes 0.

// Default font generation from TTF font
var fontDefault = Font()
fontDefault.baseSize = 16
fontDefault.glyphCount = 95

// Loading font data from memory data
// Parameters > font size: 16, no glyphs array provided (0), glyphs count: 95 (autogenerate chars array)
fontDefault.glyphs = LoadFontData(fileData, fileSize, 16, nil, 95, Int32(FontType.default.rawValue), &fontDefault.glyphCount)
// Parameters > glyphs count: 95, font size: 16, glyphs padding in image: 4 px, pack method: 0 (default)
var atlas = GenImageFontAtlas(fontDefault.glyphs, &fontDefault.recs, 95, 16, 4, 0)
fontDefault.texture = LoadTextureFromImage(atlas)
UnloadImage(atlas)

// SDF font generation from TTF font
var fontSDF = Font()
fontSDF.baseSize = 16
fontSDF.glyphCount = 95
// Parameters > font size: 16, no glyphs array provided (0), glyphs count: 0 (defaults to 95)
fontSDF.glyphs = LoadFontData(fileData, fileSize, 16, nil, 0, Int32(FontType.sdf.rawValue), &fontSDF.glyphCount)
// Parameters > glyphs count: 95, font size: 16, glyphs padding in image: 0 px, pack method: 1 (Skyline algorythm)
atlas = GenImageFontAtlas(fontSDF.glyphs, &fontSDF.recs, 95, 16, 0, 1)
fontSDF.texture = LoadTextureFromImage(atlas)
UnloadImage(atlas)

UnloadFileData(fileData)  // Free memory from loaded file

// Load SDF required shader (we use default vertex shader)
let shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/sdf.fs"))
SetTextureFilter(fontSDF.texture, .bilinear)  // Required for SDF font

var fontPosition = Vector2(x: 40, y: Float(screenHeight)/2.0 - 50)
var textSize = Vector2(x: 0.0, y: 0.0)
var fontSize: Float = 16.0
var currentFont = 0  // 0 - fontDefault, 1 - fontSDF

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    fontSize += GetMouseWheelMove()*8.0

    if fontSize < 6 { fontSize = 6 }

    if IsKeyDown(.space) { currentFont = 1 }
    else { currentFont = 0 }

    if currentFont == 0 { textSize = MeasureTextEx(fontDefault, msg, fontSize, 0) }
    else { textSize = MeasureTextEx(fontSDF, msg, fontSize, 0) }

    fontPosition.x = Float(GetScreenWidth())/2 - textSize.x/2
    fontPosition.y = Float(GetScreenHeight())/2 - textSize.y/2 + 80
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if currentFont == 1 {
            // NOTE: SDF fonts require a custom SDf shader to compute fragment color
            BeginShaderMode(shader)  // Activate SDF font shader
                DrawTextEx(fontSDF, msg, fontPosition, fontSize, 0, .black)
            EndShaderMode()  // Activate our default shader for next drawings

            DrawTexture(fontSDF.texture, 10, 10, .black)
        } else {
            DrawTextEx(fontDefault, msg, fontPosition, fontSize, 0, .black)
            DrawTexture(fontDefault.texture, 10, 10, .black)
        }

        if currentFont == 1 { DrawText("SDF!", 320, 20, 80, .red) }
        else { DrawText("default font", 315, 40, 30, .gray) }

        DrawText("FONT SIZE: 16.0", GetScreenWidth() - 240, 20, 20, .darkGray)
        DrawText(TextFormat("RENDER SIZE: %02.02f", fontSize), GetScreenWidth() - 240, 50, 20, .darkGray)
        DrawText("Use MOUSE WHEEL to SCALE TEXT!", GetScreenWidth() - 240, 90, 10, .darkGray)

        DrawText("HOLD SPACE to USE SDF FONT VERSION!", 340, GetScreenHeight() - 30, 20, .maroon)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(fontDefault)  // Default font unloading
UnloadFont(fontSDF)  // SDF font unloading

UnloadShader(shader)  // Unload SDF shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
