/*******************************************************************************************
*
*   raylib [core] example - random sequence
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 5.0, last time updated with raylib 5.0
*
*   Example contributed by Dalton Overmyer (@REDl3east) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 Dalton Overmyer (@REDl3east)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_random_sequence.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
struct ColorRect {
    var color = Color()
    var rect = Rectangle()
}

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
func GenerateRandomColor() -> Color {
    let color = Color(
        r: UInt8(GetRandomValue(0, 255)),
        g: UInt8(GetRandomValue(0, 255)),
        b: UInt8(GetRandomValue(0, 255)),
        a: 255
    )

    return color
}

// C allocates the sequence with RL_CALLOC and the caller frees it with RL_FREE. A Swift array
// owns its storage, so it's returned instead and nothing needs freeing.
func GenerateRandomColorRectSequence(_ rectCount: Float, _ rectWidth: Float, _ screenWidth: Float, _ screenHeight: Float) -> [ColorRect] {
    var rectangles = Array(repeating: ColorRect(), count: Int(rectCount))

    // LoadRandomSequence() still returns C memory, which UnloadRandomSequence() frees. It
    // returns NULL only when count is larger than the range, and here they're equal.
    let seq = LoadRandomSequence(UInt32(rectCount), 0, Int(rectCount) - 1)!
    let rectSeqWidth = rectCount*rectWidth
    let startX = (screenWidth - rectSeqWidth)*0.5

    for i in 0..<Int(rectCount) {
        let rectHeight = Int(Remap(Float(seq[i]), 0, rectCount - 1, 0, screenHeight))

        rectangles[i].color = GenerateRandomColor()
        rectangles[i].rect = Rectangle(x: startX + Float(i)*rectWidth, y: screenHeight - Float(rectHeight), width: rectWidth, height: Float(rectHeight))
    }

    UnloadRandomSequence(seq)

    return rectangles
}

// C takes a pointer to the array; inout lets the function change the caller's array.
func ShuffleColorRectSequence(_ rectangles: inout [ColorRect], _ rectCount: Int) {
    let seq = LoadRandomSequence(UInt32(rectCount), 0, rectCount - 1)!

    for i1 in 0..<rectCount {
        let i2 = Int(seq[i1])

        // Swap only the color and height
        let tmp = rectangles[i1]
        rectangles[i1].color = rectangles[i2].color
        rectangles[i1].rect.height = rectangles[i2].rect.height
        rectangles[i1].rect.y = rectangles[i2].rect.y
        rectangles[i2].color = tmp.color
        rectangles[i2].rect.height = tmp.rect.height
        rectangles[i2].rect.y = tmp.rect.y
    }

    UnloadRandomSequence(seq)
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - random sequence")

var rectCount = 20
var rectSize = Float(screenWidth)/Float(rectCount)
var rectangles = GenerateRandomColorRectSequence(Float(rectCount), rectSize, Float(screenWidth), 0.75*Float(screenHeight))

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.space) { ShuffleColorRectSequence(&rectangles, rectCount) }

    if IsKeyPressed(.up) {
        rectCount += 1
        rectSize = Float(screenWidth)/Float(rectCount)

        // Re-generate random sequence with new count
        rectangles = GenerateRandomColorRectSequence(Float(rectCount), rectSize, Float(screenWidth), 0.75*Float(screenHeight))
    }

    if IsKeyPressed(.down) {
        if rectCount >= 4 {
            rectCount -= 1
            rectSize = Float(screenWidth)/Float(rectCount)

            // Re-generate random sequence with new count
            rectangles = GenerateRandomColorRectSequence(Float(rectCount), rectSize, Float(screenWidth), 0.75*Float(screenHeight))
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        for i in 0..<rectCount {
            DrawRectangleRec(rectangles[i].rect, rectangles[i].color)

            DrawText("Press SPACE to shuffle the current sequence", 10, screenHeight - 96, 20, .black)
            DrawText("Press UP to add a rectangle and generate a new sequence", 10, screenHeight - 64, 20, .black)
            DrawText("Press DOWN to remove a rectangle and generate a new sequence", 10, screenHeight - 32, 20, .black)
        }

        DrawText("Count: \(rectCount) rectangles", 10, 10, 20, .maroon)

        DrawFPS(screenWidth - 80, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
