/*******************************************************************************************
*
*   raylib [textures] example - sprite explosion
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_sprite_explosion.c.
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

let NUM_FRAMES_PER_LINE = 5
let NUM_LINES = 5

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - sprite explosion")

InitAudioDevice()

// Load explosion sound
let fxBoom: Sound = LoadSound(resourcePath("boom.wav"))

// Load explosion texture
let explosion: Texture2D = LoadTexture(resourcePath("explosion.png"))

// Init variables for animation
let frameWidth: Float = Float(explosion.width)/Float(NUM_FRAMES_PER_LINE)  // Sprite one frame rectangle width
let frameHeight: Float = Float(explosion.height)/Float(NUM_LINES)  // Sprite one frame rectangle height
var currentFrame = 0
var currentLine = 0

var frameRec = Rectangle(x: 0, y: 0, width: frameWidth, height: frameHeight)
var position = Vector2(x: 0.0, y: 0.0)

var active = false
var framesCounter = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------

    // Check for mouse button pressed and activate explosion (if not active)
    if IsMouseButtonPressed(.left) && !active {
        position = GetMousePosition()
        active = true

        position.x -= frameWidth/2.0
        position.y -= frameHeight/2.0

        PlaySound(fxBoom)
    }

    // Compute explosion animation frames
    if active {
        framesCounter += 1

        if framesCounter > 2 {
            currentFrame += 1

            if currentFrame >= NUM_FRAMES_PER_LINE {
                currentFrame = 0
                currentLine += 1

                if currentLine >= NUM_LINES {
                    currentLine = 0
                    active = false
                }
            }

            framesCounter = 0
        }
    }

    frameRec.x = frameWidth*Float(currentFrame)
    frameRec.y = frameHeight*Float(currentLine)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw explosion required frame rectangle
        if active { DrawTextureRec(explosion, frameRec, position, .white) }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(explosion)  // Unload texture
UnloadSound(fxBoom)  // Unload sound

CloseAudioDevice()

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
