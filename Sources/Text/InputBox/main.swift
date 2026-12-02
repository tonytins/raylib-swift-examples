/*******************************************************************************************
*
*   raylib [text] example - input box
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.7, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_input_box.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_INPUT_CHARS = 9

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - input box")

// C keeps the text in a char buffer with a null terminator. A Swift String needs neither,
// and passes to DrawText and MeasureText as a C string on its own.
var name = ""
var letterCount = 0

var textBox = Rectangle(x: Float(screenWidth)/2.0 - 100, y: 180, width: 225, height: 50)
var mouseOnText = false

var framesCounter = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if CheckCollisionPointRec(GetMousePosition(), textBox) { mouseOnText = true }
    else { mouseOnText = false }

    if mouseOnText {
        // Set the window's cursor to the I-Beam
        SetMouseCursor(.ibeam)

        // Get char pressed (unicode character) on the queue
        // GetCharPressed() returns an Int32 Unicode code point; 0 means the queue is empty.
        var key = GetCharPressed()

        // Check if more characters have been pressed on the same frame
        while key > 0 {
            // NOTE: Only allow keys in range [32..125]
            if (key >= 32) && (key <= 125) && (letterCount < MAX_INPUT_CHARS) {
                name.append(Character(Unicode.Scalar(UInt8(key))))
                letterCount += 1
            }

            key = GetCharPressed()  // Check next character in the queue
        }

        if IsKeyPressed(.backspace) {
            letterCount -= 1
            if letterCount < 0 { letterCount = 0 }
            if !name.isEmpty { name.removeLast() }
        }
    } else { SetMouseCursor(.default) }

    if mouseOnText { framesCounter += 1 }
    else { framesCounter = 0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("PLACE MOUSE OVER INPUT BOX!", 240, 140, 20, .gray)

        DrawRectangleRec(textBox, .lightGray)
        if mouseOnText { DrawRectangleLines(Int(textBox.x), Int(textBox.y), Int(textBox.width), Int(textBox.height), .red) }
        else { DrawRectangleLines(Int(textBox.x), Int(textBox.y), Int(textBox.width), Int(textBox.height), .darkGray) }

        DrawText(name, Int(textBox.x) + 5, Int(textBox.y) + 8, 40, .maroon)

        DrawText("INPUT CHARS: \(letterCount)/\(MAX_INPUT_CHARS)", 315, 250, 20, .darkGray)

        if mouseOnText {
            if letterCount < MAX_INPUT_CHARS {
                // Draw blinking underscore char
                if ((framesCounter/20)%2) == 0 { DrawText("_", Int(textBox.x) + 8 + MeasureText(name, 40), Int(textBox.y) + 12, 40, .maroon) }
            } else { DrawText("Press BACKSPACE to delete chars...", 230, 300, 20, .gray) }
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

// Check if any key is pressed
// NOTE: We limit keys check to keys between 32 (KEY_SPACE) and 126
func IsAnyKeyPressed() -> Bool {
    var keyPressed = false
    let key = GetKeyPressed()

    if (key >= 32) && (key <= 126) { keyPressed = true }

    return keyPressed
}
