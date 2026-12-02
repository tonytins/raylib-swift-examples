/*******************************************************************************************
*
*   raylib [textures] example - image generation
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.8, last time updated with raylib 1.8
*
*   Example contributed by Wilhem Barbier (@nounoursheureux) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Wilhem Barbier (@nounoursheureux) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_image_generation.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let NUM_TEXTURES = 9  // Currently we have 8 generation algorithms but some have multiple purposes (Linear and Square Gradients)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - image generation")

var verticalGradient: Image = GenImageGradientLinear(screenWidth, screenHeight, 0, .red, .blue)
var horizontalGradient: Image = GenImageGradientLinear(screenWidth, screenHeight, 90, .red, .blue)
var diagonalGradient: Image = GenImageGradientLinear(screenWidth, screenHeight, 45, .red, .blue)
var radialGradient: Image = GenImageGradientRadial(screenWidth, screenHeight, 0.0, .white, .black)
var squareGradient: Image = GenImageGradientSquare(screenWidth, screenHeight, 0.0, .white, .black)
var checked: Image = GenImageChecked(screenWidth, screenHeight, 32, 32, .red, .blue)
var whiteNoise: Image = GenImageWhiteNoise(screenWidth, screenHeight, 0.5)
var perlinNoise: Image = GenImagePerlinNoise(screenWidth, screenHeight, 50, 50, 4.0)
var cellular: Image = GenImageCellular(screenWidth, screenHeight, 32)

var textures = Array(repeating: Texture2D(), count: NUM_TEXTURES)

textures[0] = LoadTextureFromImage(verticalGradient)
textures[1] = LoadTextureFromImage(horizontalGradient)
textures[2] = LoadTextureFromImage(diagonalGradient)
textures[3] = LoadTextureFromImage(radialGradient)
textures[4] = LoadTextureFromImage(squareGradient)
textures[5] = LoadTextureFromImage(checked)
textures[6] = LoadTextureFromImage(whiteNoise)
textures[7] = LoadTextureFromImage(perlinNoise)
textures[8] = LoadTextureFromImage(cellular)

// Unload image data (CPU RAM)
UnloadImage(verticalGradient)
UnloadImage(horizontalGradient)
UnloadImage(diagonalGradient)
UnloadImage(radialGradient)
UnloadImage(squareGradient)
UnloadImage(checked)
UnloadImage(whiteNoise)
UnloadImage(perlinNoise)
UnloadImage(cellular)

var currentTexture = 0

SetTargetFPS(60)
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {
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

        DrawTexture(textures[currentTexture], 0, 0, .white)

        DrawRectangle(30, 400, 325, 30, Fade(.skyBlue, 0.5))
        DrawRectangleLines(30, 400, 325, 30, Fade(.white, 0.5))
        DrawText("MOUSE LEFT BUTTON to CYCLE PROCEDURAL TEXTURES", 40, 410, 10, .white)

        switch currentTexture {
            case 0: DrawText("VERTICAL GRADIENT", 560, 10, 20, .rayWhite)
            case 1: DrawText("HORIZONTAL GRADIENT", 540, 10, 20, .rayWhite)
            case 2: DrawText("DIAGONAL GRADIENT", 540, 10, 20, .rayWhite)
            case 3: DrawText("RADIAL GRADIENT", 580, 10, 20, .lightGray)
            case 4: DrawText("SQUARE GRADIENT", 580, 10, 20, .lightGray)
            case 5: DrawText("CHECKED", 680, 10, 20, .rayWhite)
            case 6: DrawText("WHITE NOISE", 640, 10, 20, .red)
            case 7: DrawText("PERLIN NOISE", 640, 10, 20, .red)
            case 8: DrawText("CELLULAR", 670, 10, 20, .rayWhite)
            default: break
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------

// Unload textures data (GPU VRAM)
for i in 0..<NUM_TEXTURES { UnloadTexture(textures[i]) }

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
