/*******************************************************************************************
*
*   raylib [textures] example - image drawing
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   NOTE: Images are loaded in CPU memory (RAM); textures are loaded in GPU memory (VRAM)
*
*   Example originally created with raylib 1.4, last time updated with raylib 1.4
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2016-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_image_drawing.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - image drawing")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)

var cat: Image = LoadImage(resourcePath("cat.png"))  // Load image in CPU memory (RAM)
ImageCrop(&cat, Rectangle(x: 100, y: 10, width: 280, height: 380))  // Crop an image piece
ImageFlipHorizontal(&cat)  // Flip cropped image horizontally
ImageResize(&cat, 150, 200)  // Resize flipped-cropped image

var parrots: Image = LoadImage(resourcePath("parrots.png"))  // Load image in CPU memory (RAM)

// Draw one image over the other with a scaling of 1.5f
ImageDraw(&parrots, cat, Rectangle(x: 0, y: 0, width: Float(cat.width), height: Float(cat.height)), Rectangle(x: 30, y: 40, width: Float(cat.width)*1.5, height: Float(cat.height)*1.5), .white)
ImageCrop(&parrots, Rectangle(x: 0, y: 50, width: Float(parrots.width), height: Float(parrots.height) - 100))  // Crop resulting image

// Draw on the image with a few image draw methods
ImageDrawPixel(&parrots, 10, 10, .rayWhite)
ImageDrawCircleLines(&parrots, 10, 10, 5, .rayWhite)
ImageDrawRectangle(&parrots, 5, 20, 10, 10, .rayWhite)

UnloadImage(cat)  // Unload image from RAM

// Load custom font for drawing on image
var font: Font = LoadFont(resourcePath("custom_jupiter_crash.png"))

// Draw over image using custom font
ImageDrawTextEx(&parrots, font, "PARROTS & CAT", Vector2(x: 300, y: 230), Float(font.baseSize), -2, .white)

UnloadFont(font)  // Unload custom font (already drawn used on image)

var texture: Texture2D = LoadTextureFromImage(parrots)  // Image converted to texture, uploaded to GPU memory (VRAM)
UnloadImage(parrots)  // Once image has been converted to texture and uploaded to VRAM, it can be unloaded from RAM

SetTargetFPS(60)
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

        DrawTexture(texture, screenWidth/2 - Int(texture.width)/2, screenHeight/2 - Int(texture.height)/2 - 40, .white)
        DrawRectangleLines(screenWidth/2 - Int(texture.width)/2, screenHeight/2 - Int(texture.height)/2 - 40, Int(texture.width), Int(texture.height), .darkGray)

        DrawText("We are drawing only one texture from various images composed!", 240, 350, 10, .darkGray)
        DrawText("Source images have been cropped, scaled, flipped and copied one over the other.", 190, 370, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Texture unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
