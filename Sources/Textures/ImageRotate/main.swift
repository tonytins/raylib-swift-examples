/*******************************************************************************************
*
*   raylib [textures] example - image rotate
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.0, last time updated with raylib 1.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_image_rotate.c.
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

let NUM_TEXTURES = 3

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - image rotate")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)
var image45: Image = LoadImage(resourcePath("raylib_logo.png"))
var image90: Image = LoadImage(resourcePath("raylib_logo.png"))
var imageNeg90: Image = LoadImage(resourcePath("raylib_logo.png"))

ImageRotate(&image45, 45)
ImageRotate(&image90, 90)
ImageRotate(&imageNeg90, -90)

var textures = Array(repeating: Texture2D(), count: NUM_TEXTURES)

textures[0] = LoadTextureFromImage(image45)
textures[1] = LoadTextureFromImage(image90)
textures[2] = LoadTextureFromImage(imageNeg90)

var currentTexture = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsMouseButtonPressed(.left) || IsKeyPressed(.right) {
        currentTexture = (currentTexture + 1)%NUM_TEXTURES  // Cycle between the textures
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTexture(textures[currentTexture], screenWidth/2 - Int(textures[currentTexture].width)/2, screenHeight/2 - Int(textures[currentTexture].height)/2, .white)

        DrawText("Press LEFT MOUSE BUTTON to rotate the image clockwise", 250, 420, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
for i in 0..<NUM_TEXTURES { UnloadTexture(textures[i]) }

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
