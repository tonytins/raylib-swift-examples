/*******************************************************************************************
*
*   raylib [text] example - words alignment
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by JP Mortiboys (@themushroompirates) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 JP Mortiboys (@themushroompirates)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_words_alignment.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// C's TextAlignment enum gives each value two names (TEXT_ALIGN_LEFT and TEXT_ALIGN_TOP are
// both 0) and the example does arithmetic on it, so plain Int constants fit better than a
// Swift enum.
let TEXT_ALIGN_LEFT = 0
let TEXT_ALIGN_TOP = 0
let TEXT_ALIGN_CENTRE = 1
let TEXT_ALIGN_MIDDLE = 1
let TEXT_ALIGN_RIGHT = 2
let TEXT_ALIGN_BOTTOM = 2

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - words alignment")

// Define the rectangle we will draw the text in
let textContainerRect = Rectangle(x: Float(screenWidth)/2-Float(screenWidth)/4, y: Float(screenHeight)/2-Float(screenHeight)/3, width: Float(screenWidth)/2, height: Float(screenHeight)*2/3)

// Some text to display the current alignment
let textAlignNameH: [String] = ["Left", "Centre", "Right"]
let textAlignNameV: [String] = ["Top", "Middle", "Bottom"]

// Define the text we're going to draw in the rectangle
// TextSplit() returns pointers into a buffer raylib reuses on the next call; Swift's split()
// gives strings the array owns.
var wordIndex = 0
let words = "raylib is a simple and easy-to-use library to enjoy videogames programming".split(separator: " ").map(String.init)
let wordCount = words.count

// Initialize the font size we're going to use
let fontSize = 40

// And of course the font...
let font = GetFontDefault()

// Initialize the alignment variables
var hAlign = TEXT_ALIGN_CENTRE
var vAlign = TEXT_ALIGN_MIDDLE

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.left) {
        if hAlign > 0 { hAlign = hAlign - 1 }
    }

    if IsKeyPressed(.right) {
        hAlign = hAlign + 1
        if hAlign > 2 { hAlign = 2 }
    }

    if IsKeyPressed(.up) {
        if vAlign > 0 { vAlign = vAlign - 1 }
    }

    if IsKeyPressed(.down) {
        vAlign = vAlign + 1
        if vAlign > 2 { vAlign = 2 }
    }

    // One word per second
    if wordCount > 0 { wordIndex = Int(GetTime())%wordCount }
    else { wordIndex = 0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.darkBlue)

        DrawText("Use Arrow Keys to change the text alignment", 20, 20, 20, .lightGray)
        DrawText("Alignment: Horizontal = \(textAlignNameH[hAlign]), Vertical = \(textAlignNameV[vAlign])", 20, 40, 20, .lightGray)

        DrawRectangleRec(textContainerRect, .blue)

        // Get the size of the text to draw
        let textSize: Vector2 = MeasureTextEx(font, words[wordIndex], Float(fontSize), Float(fontSize)*0.1)

        // Calculate the top-left text position based on the rectangle and alignment
        let textPos: Vector2 = Vector2(x: textContainerRect.x + Lerp(0.0, textContainerRect.width  - textSize.x, (Float(hAlign))*0.5), y: textContainerRect.y + Lerp(0.0, textContainerRect.height - textSize.y, (Float(vAlign))*0.5))

        // Draw the text
        DrawTextEx(font, words[wordIndex], textPos, Float(fontSize), Float(fontSize)*0.1, .rayWhite)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
