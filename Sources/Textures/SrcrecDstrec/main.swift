/*******************************************************************************************
*
*   raylib [textures] example - srcrec dstrec
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 1.3
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_srcrec_dstrec.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - srcrec dstrec")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)

var scarfy: Texture2D = LoadTexture(resourcePath("scarfy.png"))  // Texture loading

let frameWidth = Int(scarfy.width)/6
let frameHeight = Int(scarfy.height)

// Source rectangle (part of the texture to use for drawing)
var sourceRec = Rectangle(x: 0.0, y: 0.0, width: Float(frameWidth), height: Float(frameHeight))

// Destination rectangle (screen rectangle where drawing part of texture)
var destRec = Rectangle(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0, width: Float(frameWidth)*2.0, height: Float(frameHeight)*2.0)

// Origin of the texture (rotation/scale point), it's relative to destination rectangle size
var origin = Vector2(x: Float(frameWidth), y: Float(frameHeight))

var rotation = 0

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    rotation += 1
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // NOTE: Using DrawTexturePro() we can easily rotate and scale the part of the texture we draw
        // sourceRec defines the part of the texture we use for drawing
        // destRec defines the rectangle where our texture part will fit (scaling it to fit)
        // origin defines the point of the texture used as reference for rotation and scaling
        // rotation defines the texture rotation (using origin as rotation point)
        DrawTexturePro(scarfy, sourceRec, destRec, origin, Float(rotation), .white)

        DrawLine(Int(destRec.x), 0, Int(destRec.x), screenHeight, .gray)
        DrawLine(0, Int(destRec.y), screenWidth, Int(destRec.y), .gray)

        DrawText("(c) Scarfy sprite by Eiden Marsal", screenWidth - 200, screenHeight - 20, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(scarfy)  // Texture unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
