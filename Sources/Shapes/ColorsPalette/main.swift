/*******************************************************************************************
*
*   raylib [shapes] example - colors palette
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.0, last time updated with raylib 2.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_colors_palette.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_COLORS_COUNT = 21  // Number of colors available

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - colors palette")

// C's fixed-size arrays become Swift arrays; nothing changes them, so they're constants.
let colors: [Color] = [Color.darkGray, Color.maroon, Color.orange, Color.darkGreen, Color.darkBlue, Color.darkPurple, Color.darkBrown, Color.gray, Color.red, Color.gold, Color.lime, Color.blue, Color.violet, Color.brown, Color.lightGray, Color.pink, Color.yellow, Color.green, Color.skyBlue, Color.purple, Color.beige]

let colorNames: [String] = ["DARKGRAY", "MAROON", "ORANGE", "DARKGREEN", "DARKBLUE", "DARKPURPLE", "DARKBROWN", "GRAY", "RED", "GOLD", "LIME", "BLUE", "VIOLET", "BROWN", "LIGHTGRAY", "PINK", "YELLOW", "GREEN", "SKYBLUE", "PURPLE", "BEIGE"]

var colorsRecs = Array(repeating: Rectangle(), count: MAX_COLORS_COUNT)  // Rectangles array

// Fills colorsRecs data (for every rectangle)
for i in 0..<MAX_COLORS_COUNT {
    // Each Int converts to Float explicitly. Without them, Swift can't settle the
    // expression's types quickly and stops with "unable to type-check".
    colorsRecs[i].x = 20.0 + 100.0 * Float(i%7) + 10.0 * Float(i%7)
    colorsRecs[i].y = 80.0 + 100.0 * Float(i/7) + 10.0 * (Float(i)/7)
    colorsRecs[i].width = 100.0
    colorsRecs[i].height = 100.0
}

var colorState = Array(repeating: 0, count: MAX_COLORS_COUNT)  // Color state: 0-DEFAULT, 1-MOUSE_HOVER

var mousePoint = Vector2(x: 0.0, y: 0.0)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    mousePoint = GetMousePosition()

    for i in 0..<MAX_COLORS_COUNT {
        if CheckCollisionPointRec(mousePoint, colorsRecs[i]) { colorState[i] = 1 }
        else { colorState[i] = 0 }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("raylib colors palette", 28, 42, 20, .black)
        DrawText("press SPACE to see all colors", GetScreenWidth() - 180, GetScreenHeight() - 40, 10, .gray)

        for i in 0..<MAX_COLORS_COUNT {  // Draw all rectangles
            DrawRectangleRec(colorsRecs[i], Fade(colors[i], colorState[i] != 0 ? 0.6 : 1.0))

            // C treats a nonzero int as true; Swift needs the comparison spelled out.
            if IsKeyDown(.space) || colorState[i] != 0 {
                DrawRectangle(Int(colorsRecs[i].x), Int(colorsRecs[i].y + colorsRecs[i].height - 26), Int(colorsRecs[i].width), 20, .black)
                DrawRectangleLinesEx(colorsRecs[i], 6, Fade(.black, 0.3))
                DrawText(colorNames[i], Int(colorsRecs[i].x + colorsRecs[i].width - Float(MeasureText(colorNames[i], 10)) - 12), Int(colorsRecs[i].y + colorsRecs[i].height - 20), 10, colors[i])
            }
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
