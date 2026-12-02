/*******************************************************************************************
*
*   raylib [textures] example - blend modes
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   NOTE: Images are loaded in CPU memory (RAM); textures are loaded in GPU memory (VRAM)
*
*   Example originally created with raylib 3.5, last time updated with raylib 3.5
*
*   Example contributed by Karlo Licudine (@accidentalrebel) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2020-2025 Karlo Licudine (@accidentalrebel)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_blend_modes.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - blend modes")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)
var bgImage: Image = LoadImage(resourcePath("cyberpunk_street_background.png"))  // Loaded in CPU memory (RAM)
var bgTexture: Texture2D = LoadTextureFromImage(bgImage)  // Image converted to texture, GPU memory (VRAM)

var fgImage: Image = LoadImage(resourcePath("cyberpunk_street_foreground.png"))  // Loaded in CPU memory (RAM)
var fgTexture: Texture2D = LoadTextureFromImage(fgImage)  // Image converted to texture, GPU memory (VRAM)

// Once image has been converted to texture and uploaded to VRAM, it can be unloaded from RAM
UnloadImage(bgImage)
UnloadImage(fgImage)

let blendCountMax = 4
var blendMode: BlendMode = .alpha

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.space) {
        // C counts the mode up as an int; this steps through BlendMode's raw values the same way
        if blendMode.rawValue >= (blendCountMax - 1) { blendMode = .alpha }
        else { blendMode = BlendMode(rawValue: blendMode.rawValue + 1)! }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTexture(bgTexture, screenWidth/2 - Int(bgTexture.width)/2, screenHeight/2 - Int(bgTexture.height)/2, .white)

        // Apply the blend mode and then draw the foreground texture
        BeginBlendMode(blendMode)
            DrawTexture(fgTexture, screenWidth/2 - Int(fgTexture.width)/2, screenHeight/2 - Int(fgTexture.height)/2, .white)
        EndBlendMode()

        // Draw the texts
        DrawText("Press SPACE to change blend modes.", 310, 350, 10, .gray)

        switch blendMode {
            case .alpha: DrawText("Current: BLEND_ALPHA", (screenWidth/2) - 60, 370, 10, .gray)
            case .additive: DrawText("Current: BLEND_ADDITIVE", (screenWidth/2) - 60, 370, 10, .gray)
            case .multiplied: DrawText("Current: BLEND_MULTIPLIED", (screenWidth/2) - 60, 370, 10, .gray)
            case .addColors: DrawText("Current: BLEND_ADD_COLORS", (screenWidth/2) - 60, 370, 10, .gray)
            default: break
        }

        DrawText("(c) Cyberpunk Street Environment by Luis Zuno (@ansimuz)", screenWidth - 330, screenHeight - 20, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(fgTexture)  // Unload foreground texture
UnloadTexture(bgTexture)  // Unload background texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
