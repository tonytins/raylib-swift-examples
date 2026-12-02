/*******************************************************************************************
*
*   raylib [textures] example - image channel
*
*   NOTE: Images are loaded in CPU memory (RAM); textures are loaded in GPU memory (VRAM)
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Bruno Cabral (@brccabral) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2024-2025 Bruno Cabral (@brccabral) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_image_channel.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - image channel")

var fudesumiImage: Image = LoadImage(resourcePath("fudesumi.png"))

var imageAlpha: Image = ImageFromChannel(fudesumiImage, 3)
ImageAlphaMask(&imageAlpha, imageAlpha)

var imageRed: Image = ImageFromChannel(fudesumiImage, 0)
ImageAlphaMask(&imageRed, imageAlpha)

var imageGreen: Image = ImageFromChannel(fudesumiImage, 1)
ImageAlphaMask(&imageGreen, imageAlpha)

var imageBlue: Image = ImageFromChannel(fudesumiImage, 2)
ImageAlphaMask(&imageBlue, imageAlpha)

var backgroundImage: Image = GenImageChecked(screenWidth, screenHeight, screenWidth/20, screenHeight/20, .orange, .yellow)

var fudesumiTexture: Texture2D = LoadTextureFromImage(fudesumiImage)
var textureAlpha: Texture2D = LoadTextureFromImage(imageAlpha)
var textureRed: Texture2D = LoadTextureFromImage(imageRed)
var textureGreen: Texture2D = LoadTextureFromImage(imageGreen)
var textureBlue: Texture2D = LoadTextureFromImage(imageBlue)
var backgroundTexture: Texture2D = LoadTextureFromImage(backgroundImage)

UnloadImage(fudesumiImage)
UnloadImage(imageAlpha)
UnloadImage(imageRed)
UnloadImage(imageGreen)
UnloadImage(imageBlue)
UnloadImage(backgroundImage)

var fudesumiRec = Rectangle(x: 0, y: 0, width: Float(fudesumiImage.width), height: Float(fudesumiImage.height))

var fudesumiPos = Rectangle(x: 50, y: 10, width: Float(fudesumiImage.width)*0.8, height: Float(fudesumiImage.height)*0.8)
var redPos = Rectangle(x: 410, y: 10, width: fudesumiPos.width/2.0, height: fudesumiPos.height/2.0)
var greenPos = Rectangle(x: 600, y: 10, width: fudesumiPos.width/2.0, height: fudesumiPos.height/2.0)
var bluePos = Rectangle(x: 410, y: 230, width: fudesumiPos.width/2.0, height: fudesumiPos.height/2.0)
var alphaPos = Rectangle(x: 600, y: 230, width: fudesumiPos.width/2.0, height: fudesumiPos.height/2.0)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Nothing to update...
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        DrawTexture(backgroundTexture, 0, 0, .white)
        DrawTexturePro(fudesumiTexture, fudesumiRec, fudesumiPos, Vector2(x: 0, y: 0), 0, .white)

        DrawTexturePro(textureRed, fudesumiRec, redPos, Vector2(x: 0, y: 0), 0, .red)
        DrawTexturePro(textureGreen, fudesumiRec, greenPos, Vector2(x: 0, y: 0), 0, .green)
        DrawTexturePro(textureBlue, fudesumiRec, bluePos, Vector2(x: 0, y: 0), 0, .blue)
        DrawTexturePro(textureAlpha, fudesumiRec, alphaPos, Vector2(x: 0, y: 0), 0, .white)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(backgroundTexture)
UnloadTexture(fudesumiTexture)
UnloadTexture(textureRed)
UnloadTexture(textureGreen)
UnloadTexture(textureBlue)
UnloadTexture(textureAlpha)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
