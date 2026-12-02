/*******************************************************************************************
*
*   raylib [textures] example - background scrolling
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 2.0, last time updated with raylib 2.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_background_scrolling.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - background scrolling")

// NOTE: Be careful, background width must be equal or bigger than screen width
// if not, texture should be draw more than two times for scrolling effect
var background: Texture2D = LoadTexture(resourcePath("cyberpunk_street_background.png"))
var midground: Texture2D = LoadTexture(resourcePath("cyberpunk_street_midground.png"))
var foreground: Texture2D = LoadTexture(resourcePath("cyberpunk_street_foreground.png"))

var scrollingBack: Float = 0.0
var scrollingMid: Float = 0.0
var scrollingFore: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    scrollingBack -= 0.1
    scrollingMid -= 0.5
    scrollingFore -= 1.0

    // NOTE: Texture is scaled twice its size, so it sould be considered on scrolling
    if scrollingBack <= -Float(background.width)*2 { scrollingBack = 0 }
    if scrollingMid <= -Float(midground.width)*2 { scrollingMid = 0 }
    if scrollingFore <= -Float(foreground.width)*2 { scrollingFore = 0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(GetColor(0x052c46ff))

        // Draw background image twice
        // NOTE: Texture is scaled twice its size
        DrawTextureEx(background, Vector2(x: scrollingBack, y: 20), 0.0, 2.0, .white)
        DrawTextureEx(background, Vector2(x: Float(background.width)*2 + scrollingBack, y: 20), 0.0, 2.0, .white)

        // Draw midground image twice
        DrawTextureEx(midground, Vector2(x: scrollingMid, y: 20), 0.0, 2.0, .white)
        DrawTextureEx(midground, Vector2(x: Float(midground.width)*2 + scrollingMid, y: 20), 0.0, 2.0, .white)

        // Draw foreground image twice
        DrawTextureEx(foreground, Vector2(x: scrollingFore, y: 70), 0.0, 2.0, .white)
        DrawTextureEx(foreground, Vector2(x: Float(foreground.width)*2 + scrollingFore, y: 70), 0.0, 2.0, .white)

        DrawText("BACKGROUND SCROLLING & PARALLAX", 10, 10, 20, .red)
        DrawText("(c) Cyberpunk Street Environment by Luis Zuno (@ansimuz)", screenWidth - 330, screenHeight - 20, 10, .rayWhite)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(background)  // Unload background texture
UnloadTexture(midground)  // Unload midground texture
UnloadTexture(foreground)  // Unload foreground texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
