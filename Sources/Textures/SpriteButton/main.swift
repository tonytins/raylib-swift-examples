/*******************************************************************************************
*
*   raylib [textures] example - sprite button
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 2.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_sprite_button.c.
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

let NUM_FRAMES = 3  // Number of frames (rectangles) for the button sprite texture

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - sprite button")

InitAudioDevice()  // Initialize audio device

let fxButton: Sound = LoadSound(resourcePath("buttonfx.wav"))  // Load button sound
let button: Texture2D = LoadTexture(resourcePath("button.png"))  // Load button texture

// Define frame rectangle for drawing
let frameHeight: Float = Float(button.height)/Float(NUM_FRAMES)
var sourceRec = Rectangle(x: 0, y: 0, width: Float(button.width), height: frameHeight)

// Define button bounds on screen
let btnBounds = Rectangle(x: Float(screenWidth)/2.0 - Float(button.width)/2.0, y: Float(screenHeight)/2.0 - Float(button.height)/Float(NUM_FRAMES)/2.0, width: Float(button.width), height: frameHeight)

var btnState = 0  // Button state: 0-NORMAL, 1-MOUSE_HOVER, 2-PRESSED
var btnAction = false  // Button action should be activated

var mousePoint = Vector2(x: 0.0, y: 0.0)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    mousePoint = GetMousePosition()
    btnAction = false

    // Check button state
    if CheckCollisionPointRec(mousePoint, btnBounds) {
        if IsMouseButtonDown(.left) { btnState = 2 }
        else { btnState = 1 }

        if IsMouseButtonReleased(.left) { btnAction = true }
    } else { btnState = 0 }

    if btnAction {
        PlaySound(fxButton)

        // TODO: Any desired action
    }

    // Calculate button frame rectangle to draw depending on button state
    sourceRec.y = Float(btnState)*frameHeight
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTextureRec(button, sourceRec, Vector2(x: btnBounds.x, y: btnBounds.y), .white)  // Draw button frame

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(button)  // Unload button texture
UnloadSound(fxButton)  // Unload sound

CloseAudioDevice()  // Close audio device

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
