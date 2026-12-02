/*******************************************************************************************
*
*   raylib [textures] example - sprite animation
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 1.3
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_sprite_animation.c.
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

let MAX_FRAME_SPEED = 15
let MIN_FRAME_SPEED = 1

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - sprite animation")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)
var scarfy: Texture2D = LoadTexture(resourcePath("scarfy.png"))  // Texture loading

var position = Vector2(x: 350.0, y: 280.0)
var frameRec = Rectangle(x: 0.0, y: 0.0, width: Float(scarfy.width)/6, height: Float(scarfy.height))
var currentFrame = 0

var framesCounter = 0
var framesSpeed = 8  // Number of spritesheet frames shown by second

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    framesCounter += 1

    if framesCounter >= (60/framesSpeed) {
        framesCounter = 0
        currentFrame += 1

        if currentFrame > 5 { currentFrame = 0 }

        frameRec.x = Float(currentFrame)*Float(scarfy.width)/6
    }

    // Control frames speed
    if IsKeyPressed(.right) { framesSpeed += 1 }
    else if IsKeyPressed(.left) { framesSpeed -= 1 }

    if framesSpeed > MAX_FRAME_SPEED { framesSpeed = MAX_FRAME_SPEED }
    else if framesSpeed < MIN_FRAME_SPEED { framesSpeed = MIN_FRAME_SPEED }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTexture(scarfy, 15, 40, .white)
        DrawRectangleLines(15, 40, Int(scarfy.width), Int(scarfy.height), .lime)
        DrawRectangleLines(15 + Int(frameRec.x), 40 + Int(frameRec.y), Int(frameRec.width), Int(frameRec.height), .red)

        DrawText("FRAME SPEED: ", 165, 210, 10, .darkGray)
        DrawText(TextFormat("%02i FPS", Int32(framesSpeed)), 575, 210, 10, .darkGray)
        DrawText("PRESS RIGHT/LEFT KEYS to CHANGE SPEED!", 290, 240, 10, .darkGray)

        for i in 0..<MAX_FRAME_SPEED {
            if i < framesSpeed { DrawRectangle(250 + 21*i, 205, 20, 20, .red) }
            DrawRectangleLines(250 + 21*i, 205, 20, 20, .maroon)
        }

        DrawTextureRec(scarfy, frameRec, position, .white)  // Draw part of the texture

        DrawText("(c) Scarfy sprite by Eiden Marsal", screenWidth - 200, screenHeight - 20, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(scarfy)  // Texture unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
