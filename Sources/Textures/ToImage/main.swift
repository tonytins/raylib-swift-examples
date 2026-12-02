/*******************************************************************************************
*
*   raylib [textures] example - to image
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   NOTE: Images are loaded in CPU memory (RAM); textures are loaded in GPU memory (VRAM)
*
*   Example originally created with raylib 1.3, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_to_image.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - to image")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)

var image: Image = LoadImage(resourcePath("raylib_logo.png"))  // Load image data into CPU memory (RAM)
var texture: Texture2D = LoadTextureFromImage(image)  // Image converted to texture, GPU memory (RAM -> VRAM)
UnloadImage(image)  // Unload image data from CPU memory (RAM)

image = LoadImageFromTexture(texture)  // Load image from GPU texture (VRAM -> RAM)
UnloadTexture(texture)  // Unload texture from GPU memory (VRAM)

texture = LoadTextureFromImage(image)  // Recreate texture from retrieved image data (RAM -> VRAM)
UnloadImage(image)  // Unload retrieved image data from CPU memory (RAM)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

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

        DrawTexture(texture, screenWidth/2 - Int(texture.width)/2, screenHeight/2 - Int(texture.height)/2, .white)

        DrawText("this IS a texture loaded from an image!", 300, 370, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Texture unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
