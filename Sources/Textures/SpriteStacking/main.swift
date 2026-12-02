/*******************************************************************************************
*
*   raylib [textures] example - sprite stacking
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Robin (@RobinsAviary) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Redbooth model (c) 2017-2025 @kluchek under https://creativecommons.org/licenses/by/4.0/ https://github.com/kluchek/vox-models/
*   Copyright (c) 2025 Robin (@RobinsAviary)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_sprite_stacking.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - sprite stacking")

let booth: Texture2D = LoadTexture(resourcePath("booth.png"))

let stackScale: Float = 3.0  // Overall scale of the stacked sprite
var stackSpacing: Float = 2.0  // Vertical spacing between each layer
let stackCount = 122  // Number of layers, used for calculating the size of a single slice
var rotationSpeed: Float = 30.0  // Stacked sprites rotation speed
var rotation: Float = 0.0  // Current rotation of the stacked sprite
let speedChange: Float = 0.25  // Amount speed will change by when the user presses A/D

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Use mouse wheel to affect stack separation
    stackSpacing += GetMouseWheelMove()*0.1
    stackSpacing = Clamp(stackSpacing, 0.0, 5.0)

    // Add a positive/negative offset to spin right/left at different speeds
    if IsKeyDown(.left) || IsKeyDown(.a) { rotationSpeed -= speedChange }
    if IsKeyDown(.right) || IsKeyDown(.d) { rotationSpeed += speedChange }

    rotation += rotationSpeed*GetFrameTime()
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Get the size of a single slice
        let frameWidth: Float = Float(booth.width)
        let frameHeight: Float = Float(booth.height)/Float(stackCount)

        // Get the scaled resolution to draw at
        let scaledWidth: Float = frameWidth*stackScale
        let scaledHeight: Float = frameHeight*stackScale

        // Draw the stacked sprite, rotated to the correct angle, with an vertical offset applied based on its y location
        for i in stride(from: stackCount - 1, through: 0, by: -1) {
            // Center vertically
            let source = Rectangle(x: 0.0, y: Float(i)*frameHeight, width: frameWidth, height: frameHeight)
            let dest = Rectangle(x: Float(screenWidth)/2.0, y: (Float(screenHeight)/2.0) + (Float(i)*stackSpacing) - (stackSpacing*Float(stackCount)/2.0), width: scaledWidth, height: scaledHeight)
            let origin = Vector2(x: scaledWidth/2.0, y: scaledHeight/2.0)

            DrawTexturePro(booth, source, dest, origin, rotation, .white)
        }

        DrawText("A/D to spin\nmouse wheel to change separation (aka 'angle')", 10, 10, 20, .darkGray)
        DrawText(TextFormat("current spacing: %.01f", stackSpacing), 10, 50, 20, .darkGray)
        DrawText(TextFormat("current speed: %.02f", rotationSpeed), 10, 70, 20, .darkGray)
        DrawText("redbooth model (c) kluchek under cc 4.0", 10, 420, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(booth)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
