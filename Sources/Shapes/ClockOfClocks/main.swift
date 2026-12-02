/*******************************************************************************************
*
*   raylib [shapes] example - clock of clocks
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 6.0
*
*   Example contributed by JP Mortiboys (@themushroompirates) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 JP Mortiboys (@themushroompirates)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_clock_of_clocks.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

// Foundation for time() and localtime(), which C gets from time.h.
import Foundation
import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shapes] example - clock of clocks")

let bgColor: Color = ColorLerp(.darkBlue, .black, 0.75)
let handsColor: Color = ColorLerp(.yellow, .rayWhite, 0.25)

let clockFaceSize: Float = 24
let clockFaceSpacing: Float = 8.0
let sectionSpacing: Float = 16.0

let TL: Vector2 = Vector2(x: 0.0, y: 90.0)  // Top-left corner
let TR: Vector2 = Vector2(x: 90.0, y: 180.0)  // Top-right corner
let BR: Vector2 = Vector2(x: 180.0, y: 270.0)  // Bottom-right corner
let BL: Vector2 = Vector2(x: 0.0, y: 270.0)  // Bottom-left corner
let HH: Vector2 = Vector2(x: 0.0, y: 180.0)  // Horizontal line
let VV: Vector2 = Vector2(x: 90.0, y: 270.0)  // Vertical line
let ZZ: Vector2 = Vector2(x: 135.0, y: 135.0)  // Not relevant

let digitAngles: [[Vector2]] = [
    /* 0 */ [TL,HH,HH,TR, /* */ VV,TL,TR,VV,/* */ VV,VV,VV,VV,/* */ VV,VV,VV,VV,/* */ VV,BL,BR,VV,/* */ BL,HH,HH,BR],
    /* 1 */ [TL,HH,TR,ZZ, /* */ BL,TR,VV,ZZ,/* */ ZZ,VV,VV,ZZ,/* */ ZZ,VV,VV,ZZ,/* */ TL,BR,BL,TR,/* */ BL,HH,HH,BR],
    /* 2 */ [TL,HH,HH,TR, /* */ BL,HH,TR,VV,/* */ TL,HH,BR,VV,/* */ VV,TL,HH,BR,/* */ VV,BL,HH,TR,/* */ BL,HH,HH,BR],
    /* 3 */ [TL,HH,HH,TR, /* */ BL,HH,TR,VV,/* */ TL,HH,BR,VV,/* */ BL,HH,TR,VV,/* */ TL,HH,BR,VV,/* */ BL,HH,HH,BR],
    /* 4 */ [TL,TR,TL,TR, /* */ VV,VV,VV,VV,/* */ VV,BL,BR,VV,/* */ BL,HH,TR,VV,/* */ ZZ,ZZ,VV,VV,/* */ ZZ,ZZ,BL,BR],
    /* 5 */ [TL,HH,HH,TR, /* */ VV,TL,HH,BR,/* */ VV,BL,HH,TR,/* */ BL,HH,TR,VV,/* */ TL,HH,BR,VV,/* */ BL,HH,HH,BR],
    /* 6 */ [TL,HH,HH,TR, /* */ VV,TL,HH,BR,/* */ VV,BL,HH,TR,/* */ VV,TL,TR,VV,/* */ VV,BL,BR,VV,/* */ BL,HH,HH,BR],
    /* 7 */ [TL,HH,HH,TR, /* */ BL,HH,TR,VV,/* */ ZZ,ZZ,VV,VV,/* */ ZZ,ZZ,VV,VV,/* */ ZZ,ZZ,VV,VV,/* */ ZZ,ZZ,BL,BR],
    /* 8 */ [TL,HH,HH,TR, /* */ VV,TL,TR,VV,/* */ VV,BL,BR,VV,/* */ VV,TL,TR,VV,/* */ VV,BL,BR,VV,/* */ BL,HH,HH,BR],
    /* 9 */ [TL,HH,HH,TR, /* */ VV,TL,TR,VV,/* */ VV,BL,BR,VV,/* */ BL,HH,TR,VV,/* */ TL,HH,BR,VV,/* */ BL,HH,HH,BR],
]

// Time for the hands to move to the new position (in seconds); this must be <1s
let handsMoveDuration: Float = 0.5

var prevSeconds = -1
var currentAngles = Array(repeating: Array(repeating: Vector2(), count: 24), count: 6)
var srcAngles = Array(repeating: Array(repeating: Vector2(), count: 24), count: 6)
var dstAngles = Array(repeating: Array(repeating: Vector2(), count: 24), count: 6)

var handsMoveTimer: Float = 0.0
var hourMode = 24

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Get the current time
    var rawtime = time(nil)
    // localtime() returns a pointer, which C reads with ->; pointee copies the struct it points to.
    let timeinfo = localtime(&rawtime).pointee

    if timeinfo.tm_sec != prevSeconds {
        // The time has changed, so we need to move the hands to the new positions
        prevSeconds = Int(timeinfo.tm_sec)

        // Format the current time so we can access the individual digits
        // An array of characters, so each digit can be read by index as in C.
        let clockDigits = Array(TextFormat("%02d%02d%02d", timeinfo.tm_hour%Int32(hourMode), timeinfo.tm_min, timeinfo.tm_sec))

        // Fetch where we want all the hands to be
        for digit in 0..<6 {
            for cell in 0..<24 {
                srcAngles[digit][cell] = currentAngles[digit][cell]
                dstAngles[digit][cell] = digitAngles[clockDigits[digit].wholeNumberValue!][cell]

                // Quick exception for 12h mode
                if (digit == 0) && (hourMode == 12) && (clockDigits[0] == "0") { dstAngles[digit][cell] = ZZ }
                if srcAngles[digit][cell].x > dstAngles[digit][cell].x { srcAngles[digit][cell].x -= 360.0 }
                if srcAngles[digit][cell].y > dstAngles[digit][cell].y { srcAngles[digit][cell].y -= 360.0 }
            }
        }

        // Reset the timer
        handsMoveTimer = -GetFrameTime()
    }

    // Now let's animate all the hands if we need to
    if handsMoveTimer < handsMoveDuration {
        // Increase the timer but don't go above the maximum
        handsMoveTimer = Clamp(handsMoveTimer + GetFrameTime(), 0, handsMoveDuration)

        // Calculate the%completion of the animation
        var t: Float = handsMoveTimer/handsMoveDuration

        // A little cheeky smoothstep
        t = t*t*(3.0 - 2.0*t)

        for digit in 0..<6 {
            for cell in 0..<24 {
                currentAngles[digit][cell].x = Lerp(srcAngles[digit][cell].x, dstAngles[digit][cell].x, t)
                currentAngles[digit][cell].y = Lerp(srcAngles[digit][cell].y, dstAngles[digit][cell].y, t)
            }
        }
    }

    // Handle input
    if IsKeyPressed(.space) { hourMode = 36 - hourMode }  // Toggle between 12 and 24 hour mode with space
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(bgColor)

        DrawText("\(hourMode)-h mode, space to change", 10, 30, 20, .rayWhite)

        var xOffset: Float = 4.0

        for digit in 0..<6 {
            for row in 0..<6 {
                for col in 0..<4 {
                    let centre: Vector2 = Vector2(x: xOffset + Float(col)*(clockFaceSize+clockFaceSpacing) + clockFaceSize*0.5, y: 100 + Float(row)*(clockFaceSize+clockFaceSpacing) + clockFaceSize*0.5)

                    DrawRing(centre, clockFaceSize*0.5 - 2.0, clockFaceSize*0.5, 0, 360, 24, .darkGray)

                    // Big hand
                    DrawRectanglePro( Rectangle(x: centre.x, y: centre.y, width: clockFaceSize*0.5+4.0, height: 4.0), Vector2(x: 2.0, y: 2.0), currentAngles[digit][row*4+col].x, handsColor )

                    // Little hand
                    DrawRectanglePro( Rectangle(x: centre.x, y: centre.y, width: clockFaceSize*0.5+2.0, height: 4.0), Vector2(x: 2.0, y: 2.0), currentAngles[digit][row*4+col].y, handsColor )
                }
            }

            xOffset += (clockFaceSize+clockFaceSpacing)*4
            if digit%2 == 1 {
                DrawRing(Vector2(x: xOffset + 4.0, y: 160.0), 6.0, 8.0, 0.0, 360.0, 24, handsColor)
                DrawRing(Vector2(x: xOffset + 4.0, y: 225.0), 6.0, 8.0, 0.0, 360.0, 24, handsColor)
                xOffset += sectionSpacing
            }
        }

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
