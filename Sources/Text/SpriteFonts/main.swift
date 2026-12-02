/*******************************************************************************************
*
*   raylib [text] example - sprite fonts
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   NOTE: raylib is distributed with some free to use fonts (even for commercial pourposes!)
*         To view details and credits for those fonts, check raylib license file
*
*   Example originally created with raylib 1.7, last time updated with raylib 3.7
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_sprite_fonts.c.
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

let MAX_FONTS = 8

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - sprite fonts")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)
let fonts: [Font] = [
    LoadFont(resourcePath("sprite_fonts/alagard.png")),
    LoadFont(resourcePath("sprite_fonts/pixelplay.png")),
    LoadFont(resourcePath("sprite_fonts/mecha.png")),
    LoadFont(resourcePath("sprite_fonts/setback.png")),
    LoadFont(resourcePath("sprite_fonts/romulus.png")),
    LoadFont(resourcePath("sprite_fonts/pixantiqua.png")),
    LoadFont(resourcePath("sprite_fonts/alpha_beta.png")),
    LoadFont(resourcePath("sprite_fonts/jupiter_crash.png")),
]

let messages = [
    "ALAGARD FONT designed by Hewett Tsoi",
    "PIXELPLAY FONT designed by Aleksander Shevchuk",
    "MECHA FONT designed by Captain Falcon",
    "SETBACK FONT designed by Brian Kent (AEnigma)",
    "ROMULUS FONT designed by Hewett Tsoi",
    "PIXANTIQUA FONT designed by Gerhard Grossmann",
    "ALPHA_BETA FONT designed by Brian Kent (AEnigma)",
    "JUPITER_CRASH FONT designed by Brian Kent (AEnigma)",
]

let spacings = [2, 4, 8, 4, 3, 4, 4, 1]

var positions = Array(repeating: Vector2(x: 0, y: 0), count: MAX_FONTS)

for i in 0..<MAX_FONTS {
    positions[i].x = Float(screenWidth)/2.0 - MeasureTextEx(fonts[i], messages[i], Float(fonts[i].baseSize)*2.0, Float(spacings[i])).x/2.0
    positions[i].y = 60.0 + Float(fonts[i].baseSize) + 45.0*Float(i)
}

// Small Y position corrections
positions[3].y += 8
positions[4].y += 2
positions[7].y -= 8

let colors: [Color] = [.maroon, .orange, .darkGreen, .darkBlue, .darkPurple, .lime, .gold, .red]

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

        DrawText("free sprite fonts included with raylib", 220, 20, 20, .darkGray)
        DrawLine(220, 50, 600, 50, .darkGray)

        for i in 0..<MAX_FONTS {
            DrawTextEx(fonts[i], messages[i], positions[i], Float(fonts[i].baseSize)*2.0, Float(spacings[i]), colors[i])
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------

// Fonts unloading
for font in fonts { UnloadFont(font) }

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
