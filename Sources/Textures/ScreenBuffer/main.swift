/*******************************************************************************************
*
*   raylib [textures] example - screen buffer
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Agnis Aldiņš (@nezvers) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Agnis Aldiņš (@nezvers)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_screen_buffer.c.
*   Altered from the original: translated from C to Swift; indexBuffer is sized
*   imageWidth*imageHeight rather than imageWidth*imageWidth.
*
********************************************************************************************/

import Raylib

let MAX_COLORS = 256
let SCALE_FACTOR = 2

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - screen buffer")

let imageWidth = screenWidth/SCALE_FACTOR
let imageHeight = screenHeight/SCALE_FACTOR
let flameWidth = screenWidth/SCALE_FACTOR

var palette = Array(repeating: Color(), count: MAX_COLORS)
// C allocates these with RL_CALLOC() and frees them at the end; Swift arrays free themselves.
// C sizes indexBuffer imageWidth*imageWidth, more than it uses; this is the size it needs
var indexBuffer = [UInt8](repeating: 0, count: imageWidth*imageHeight)
var flameRootBuffer = [UInt8](repeating: 0, count: flameWidth)

var screenImage: Image = GenImageColor(imageWidth, imageHeight, .black)
let screenTexture: Texture = LoadTextureFromImage(screenImage)

// Generate flame color palette
for i in 0..<MAX_COLORS {
    let t: Float = Float(i)/Float(MAX_COLORS - 1)
    let hue: Float = t*t
    let saturation: Float = t
    let value: Float = t

    palette[i] = ColorFromHSV(250.0 + 150.0*hue, saturation, value)
}

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Grow flameRoot
    for x in 2..<flameWidth {
        var flame = Int(flameRootBuffer[x])
        flame += GetRandomValue(0, 2)
        flameRootBuffer[x] = (flame > 255) ? 255: UInt8(flame)
    }

    // Transfer flameRoot to indexBuffer
    for x in 0..<flameWidth {
        let i = x + (imageHeight - 1)*imageWidth
        indexBuffer[i] = flameRootBuffer[x]
    }

    // Clear top row, because it can't move any higher
    for x in 0..<imageWidth {
        if indexBuffer[x] != 0 { indexBuffer[x] = 0 }
    }

    // Skip top row, it is already cleared
    for y in 1..<imageHeight {
        for x in 0..<imageWidth {
            let i = x + y*imageWidth
            var colorIndex = indexBuffer[i]

            if colorIndex != 0 {
                // Move pixel a row above
                indexBuffer[i] = 0
                let moveX = GetRandomValue(0, 2) - 1
                let newX = x + moveX

                if (newX > 0) && (newX < imageWidth) {
                    let iabove = i - imageWidth + moveX
                    let decay = UInt8(GetRandomValue(0, 3))
                    colorIndex -= (decay < colorIndex) ? decay : colorIndex
                    indexBuffer[iabove] = colorIndex
                }
            }
        }
    }

    // Update screenImage with palette colors
    for y in 1..<imageHeight {
        for x in 0..<imageWidth {
            let i = x + y*imageWidth
            let colorIndex = indexBuffer[i]
            let col: Color = palette[Int(colorIndex)]

            ImageDrawPixel(&screenImage, x, y, col)
        }
    }

    UpdateTexture(screenTexture, screenImage.data)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTextureEx(screenTexture, Vector2(x: 0, y: 0), 0.0, 2.0, .white)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(screenTexture)
UnloadImage(screenImage)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
