/*******************************************************************************************
*
*   raylib [textures] example - gif player
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 4.2, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_gif_player.c.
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

let MAX_FRAME_DELAY = 20
let MIN_FRAME_DELAY = 1

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - gif player")

// LoadImageAnim writes the frame count through an int pointer, so this is an Int32
var animFrames: Int32 = 0

// Load all GIF animation frames into a single Image
// NOTE: GIF data is always loaded as RGBA (32bit) by default
// NOTE: Frames are just appended one after another in image.data memory
let imScarfyAnim: Image = LoadImageAnim(resourcePath("scarfy_run.gif"), &animFrames)

// Load texture from image
// NOTE: We will update this texture when required with next frame data
// WARNING: It's not recommended to use this technique for sprites animation,
// use spritesheets instead, like illustrated in textures_sprite_anim example
let texScarfyAnim: Texture2D = LoadTextureFromImage(imScarfyAnim)

var nextFrameDataOffset = 0  // Current byte offset to next frame in image.data

var currentAnimFrame = 0  // Current animation frame to load and draw
var frameDelay = 8  // Frame delay to switch between animation frames
var frameCounter = 0  // General frames counter

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    frameCounter += 1
    if frameCounter >= frameDelay {
        // Move to next frame
        // NOTE: If final frame is reached we return to first frame
        currentAnimFrame += 1
        if currentAnimFrame >= Int(animFrames) { currentAnimFrame = 0 }

        // Get memory offset position for next frame data in image.data
        nextFrameDataOffset = Int(imScarfyAnim.width*imScarfyAnim.height)*4*currentAnimFrame

        // Update GPU texture data with next frame image data
        // WARNING: Data size (frame size) and pixel format must match already created texture
        UpdateTexture(texScarfyAnim, imScarfyAnim.data + nextFrameDataOffset)

        frameCounter = 0
    }

    // Control frames delay
    if IsKeyPressed(.right) { frameDelay += 1 }
    else if IsKeyPressed(.left) { frameDelay -= 1 }

    if frameDelay > MAX_FRAME_DELAY { frameDelay = MAX_FRAME_DELAY }
    else if frameDelay < MIN_FRAME_DELAY { frameDelay = MIN_FRAME_DELAY }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText(TextFormat("TOTAL GIF FRAMES:  %02i", animFrames), 50, 30, 20, .lightGray)
        DrawText(TextFormat("CURRENT FRAME: %02i", Int32(currentAnimFrame)), 50, 60, 20, .gray)
        DrawText(TextFormat("CURRENT FRAME IMAGE.DATA OFFSET: %02i", Int32(nextFrameDataOffset)), 50, 90, 20, .gray)

        DrawText("FRAMES DELAY: ", 100, 305, 10, .darkGray)
        DrawText(TextFormat("%02i frames", Int32(frameDelay)), 620, 305, 10, .darkGray)
        DrawText("PRESS RIGHT/LEFT KEYS to CHANGE SPEED!", 290, 350, 10, .darkGray)

        for i in 0..<MAX_FRAME_DELAY {
            if i < frameDelay { DrawRectangle(190 + 21*i, 300, 20, 20, .red) }
            DrawRectangleLines(190 + 21*i, 300, 20, 20, .maroon)
        }

        DrawTexture(texScarfyAnim, GetScreenWidth()/2 - Int(texScarfyAnim.width)/2, 140, .white)

        DrawText("(c) Scarfy sprite by Eiden Marsal", screenWidth - 200, screenHeight - 20, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texScarfyAnim)  // Unload texture
UnloadImage(imScarfyAnim)  // Unload image (contains all frames)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
