/*******************************************************************************************
*
*   raylib [textures] example - cellular automata
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.6, last time updated with raylib 5.6
*
*   Example contributed by Jordi Santonja (@JordSant) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Jordi Santonja (@JordSant)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_cellular_automata.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization constants
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450
let imageWidth = 800
let imageHeight: Int = 800/2

// Rule button sizes and positions
let drawRuleStartX = 585
let drawRuleStartY = 10
let drawRuleSpacing = 15
let drawRuleGroupSpacing = 50
let drawRuleSize = 14
let drawRuleInnerSize = 10

// Preset button sizes
let presetsSizeX = 42
let presetsSizeY = 22

let linesUpdatedPerFrame = 4

//----------------------------------------------------------------------------------
// Functions
//----------------------------------------------------------------------------------
func ComputeLine(_ image: inout Image, _ line: Int, _ rule: Int) {
    // Compute next line pixels. Boundaries are not computed, always 0
    for i in 1..<imageWidth - 1 {
        // Get, from the previous line, the 3 pixels states as a binary value
        let prevValue: Int = ((GetImageColor(image, i - 1, line - 1).r < 5) ? 4 : 0) +  // Left pixel
                              ((GetImageColor(image, i,     line - 1).r < 5) ? 2 : 0) +  // Center pixel
                              ((GetImageColor(image, i + 1, line - 1).r < 5) ? 1 : 0)  // Right pixel
        // Get next value from rule bitmask
        let currValue = (rule & (1 << prevValue))
        // Update pixel color
        ImageDrawPixel(&image, i, line, (currValue != 0) ? .black : .rayWhite)
    }
}

// Initialization
//--------------------------------------------------------------------------------------
InitWindow(screenWidth, screenHeight, "raylib [textures] example - cellular automata")

// Image that contains the cellular automaton
var image: Image = GenImageColor(imageWidth, imageHeight, .rayWhite)
// The top central pixel set as black
ImageDrawPixel(&image, imageWidth/2, 0, .black)

let texture: Texture2D = LoadTextureFromImage(image)

// Some interesting rules
let presetValues: [Int] = [18, 30, 60, 86, 102, 124, 126, 150, 182, 225]
let presetsCount = presetValues.count

// Variables
var rule = 30  // Starting rule
var line = 1  // Line to compute, starting from line 1. One point in line 0 is already set

SetTargetFPS(60)
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Handle mouse
    let mouse: Vector2 = GetMousePosition()
    var mouseInCell = -1  // -1: outside any button; 0-7: rule cells; 8+: preset cells

    // Check mouse on rule cells
    for i in 0..<8 {
        let cellX: Int = drawRuleStartX - drawRuleGroupSpacing*i + drawRuleSpacing
        let cellY: Int = drawRuleStartY + drawRuleSpacing
        if (mouse.x >= Float(cellX)) && (mouse.x <= Float(cellX + drawRuleSize)) && (mouse.y >= Float(cellY)) && (mouse.y <= Float(cellY + drawRuleSize)) {
            mouseInCell = i  // 0-7: rule cells
            break
        }
    }

    // Check mouse on preset cells
    if mouseInCell < 0 {
        for i in 0..<presetsCount {
            let cellX: Int = 4 + (presetsSizeX + 2)*(i/2)
            let cellY: Int = 2 + (presetsSizeY + 2)*(i%2)
            if (mouse.x >= Float(cellX)) && (mouse.x <= Float(cellX + presetsSizeX)) && (mouse.y >= Float(cellY)) && (mouse.y <= Float(cellY + presetsSizeY)) {
                mouseInCell = i + 8  // 8+: preset cells
                break
            }
        }
    }

    if IsMouseButtonPressed(.left) && (mouseInCell >= 0) {
        // Rule changed both by selecting a preset or toggling a bit
        if mouseInCell < 8 { rule ^= (1 << mouseInCell) }
        else { rule = presetValues[mouseInCell - 8] }

        // Reset image
        ImageClearBackground(&image, .rayWhite)
        ImageDrawPixel(&image, imageWidth/2, 0, .black)
        line = 1
    }

    // Compute next lines
    //----------------------------------------------------------------------------------
    if line < imageHeight {
        for i in 0..<linesUpdatedPerFrame where line + i < imageHeight {
            ComputeLine(&image, line + i, rule)
        }
        line += linesUpdatedPerFrame

        UpdateTexture(texture, image.data)
    }

    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.rayWhite)

        // Draw cellular automaton texture
        DrawTexture(texture, 0, screenHeight - imageHeight, .white)

        // Draw preset values
        for i in 0..<presetsCount {
            DrawText("\(presetValues[i])", 8 + (presetsSizeX + 2)*(i/2), 4 + (presetsSizeY + 2)*(i%2), 20, .gray)
            DrawRectangleLines(4 + (presetsSizeX + 2)*(i/2), 2 + (presetsSizeY + 2)*(i%2), presetsSizeX, presetsSizeY, .blue)

            // If the mouse is on this preset, highlight it
            if mouseInCell == i + 8 {
                DrawRectangleLinesEx(Rectangle(x: 2 + Float(presetsSizeX + 2)*Float(i/2), y: Float(presetsSizeY + 2)*Float(i%2), width: Float(presetsSizeX) + 4.0, height: Float(presetsSizeY) + 4.0), 3, .red)
            }
        }

        // Draw rule bits
        for i in 0..<8 {
            // The three input bits
            for j in 0..<3 {
                DrawRectangleLines(drawRuleStartX - drawRuleGroupSpacing*i + drawRuleSpacing*j, drawRuleStartY, drawRuleSize, drawRuleSize, .gray)
                if i & (4 >> j) != 0 {
                    DrawRectangle(drawRuleStartX + 2 - drawRuleGroupSpacing*i + drawRuleSpacing*j, drawRuleStartY + 2, drawRuleInnerSize, drawRuleInnerSize, .black)
                }
            }

            // The output bit
            DrawRectangleLines(drawRuleStartX - drawRuleGroupSpacing*i + drawRuleSpacing, drawRuleStartY + drawRuleSpacing, drawRuleSize, drawRuleSize, .blue)
            if rule & (1 << i) != 0 {
                DrawRectangle(drawRuleStartX + 2 - drawRuleGroupSpacing*i + drawRuleSpacing, drawRuleStartY + 2 + drawRuleSpacing, drawRuleInnerSize, drawRuleInnerSize, .black)
            }

            // If the mouse is on this rule bit, highlight it
            if mouseInCell == i {
                DrawRectangleLinesEx(Rectangle(x: Float(drawRuleStartX - drawRuleGroupSpacing*i + drawRuleSpacing) - 2.0, y: Float(drawRuleStartY + drawRuleSpacing) - 2.0, width: Float(drawRuleSize) + 4.0, height: Float(drawRuleSize) + 4.0), 3, .red)
            }
        }

        DrawText("RULE: \(rule)", drawRuleStartX + drawRuleSpacing*4, drawRuleStartY + 1, 30, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadImage(image)
UnloadTexture(texture)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
