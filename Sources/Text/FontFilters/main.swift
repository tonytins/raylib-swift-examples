/*******************************************************************************************
*
*   raylib [text] example - font filters
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   NOTE: After font loading, font texture atlas filter could be configured for a softer
*   display of the font when scaling it to different sizes, that way, it's not required
*   to generate multiple fonts at multiple sizes (as long as the scaling is not very different)
*
*   Example originally created with raylib 1.3, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_font_filters.c.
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

InitWindow(screenWidth, screenHeight, "raylib [text] example - font filters")

let msg = "Loaded Font"

// NOTE: Textures/Fonts MUST be loaded after Window initialization (OpenGL context is required)

// TTF Font loading with custom generation parameters
// nil codepoints (C's 0) calls raylib's Int32 version: raylib-swift's Int overload takes a
// non-optional pointer.
var font = LoadFontEx(resourcePath("KAISG.ttf"), 96, nil, 0)

// Generate mipmap levels to use trilinear filtering
// NOTE: On 2D drawing it won't be noticeable, it looks like FILTER_BILINEAR
GenTextureMipmaps(&font.texture)

var fontSize = Float(font.baseSize)
var fontPosition = Vector2(x: 40.0, y: Float(screenHeight)/2.0 - 80.0)
var textSize = Vector2(x: 0.0, y: 0.0)

// Setup texture scaling filter
SetTextureFilter(font.texture, .point)
var currentFontFilter = 0  // TEXTURE_FILTER_POINT

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    fontSize += GetMouseWheelMove()*4.0

    // Choose font texture filter method
    if IsKeyPressed(.one) {
        SetTextureFilter(font.texture, .point)
        currentFontFilter = 0
    } else if IsKeyPressed(.two) {
        SetTextureFilter(font.texture, .bilinear)
        currentFontFilter = 1
    } else if IsKeyPressed(.three) {
        // NOTE: Trilinear filter won't be noticed on 2D drawing
        SetTextureFilter(font.texture, .trilinear)
        currentFontFilter = 2
    }

    textSize = MeasureTextEx(font, msg, fontSize, 0)

    if IsKeyDown(.left) { fontPosition.x -= 10 }
    else if IsKeyDown(.right) { fontPosition.x += 10 }

    // Load a dropped TTF file dynamically (at current fontSize)
    if IsFileDropped() {
        let droppedFiles = LoadDroppedFiles()

        // NOTE: We only support first ttf file dropped
        if IsFileExtension(droppedFiles.paths[0], ".ttf") {
            UnloadFont(font)
            font = LoadFontEx(droppedFiles.paths[0], Int32(fontSize), nil, 0)
        }

        UnloadDroppedFiles(droppedFiles)  // Unload filepaths from memory
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("Use mouse wheel to change font size", 20, 20, 10, .gray)
        DrawText("Use KEY_RIGHT and KEY_LEFT to move text", 20, 40, 10, .gray)
        DrawText("Use 1, 2, 3 to change texture filter", 20, 60, 10, .gray)
        DrawText("Drop a new TTF font for dynamic loading", 20, 80, 10, .darkGray)

        DrawTextEx(font, msg, fontPosition, fontSize, 0, .black)

        // TODO: It seems texSize measurement is not accurate due to chars offsets...
        //DrawRectangleLines(fontPosition.x, fontPosition.y, textSize.x, textSize.y, RED);

        DrawRectangle(0, screenHeight - 80, screenWidth, 80, .lightGray)
        DrawText(TextFormat("Font size: %02.02f", fontSize), 20, screenHeight - 50, 10, .darkGray)
        DrawText(TextFormat("Text size: [%02.02f, %02.02f]", textSize.x, textSize.y), 20, screenHeight - 30, 10, .darkGray)
        DrawText("CURRENT TEXTURE FILTER:", 250, 400, 20, .gray)

        if currentFontFilter == 0 { DrawText("POINT", 570, 400, 20, .black) }
        else if currentFontFilter == 1 { DrawText("BILINEAR", 570, 400, 20, .black) }
        else if currentFontFilter == 2 { DrawText("TRILINEAR", 570, 400, 20, .black) }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(font)  // Font unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
