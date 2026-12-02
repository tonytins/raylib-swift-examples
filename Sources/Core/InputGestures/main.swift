/*******************************************************************************************
*
*   raylib [core] example - input gestures
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.4, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2016-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_input_gestures.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_GESTURE_STRINGS = 20

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - input gestures")

var touchPosition = Vector2(x: 0, y: 0)
var touchArea = Rectangle(x: 220, y: 10, width: Float(screenWidth) - 230.0, height: Float(screenHeight) - 20.0)

var gesturesCount = 0
var gestureStrings = Array(repeating: "", count: MAX_GESTURE_STRINGS)

var currentGesture: Gesture = .none
var lastGesture: Gesture = .none

//SetGesturesEnabled(0b0000000000001001);   // Enable only some gestures to be detected

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    lastGesture = currentGesture
    // GetGestureDetected() returns a C int, so it's wrapped back into the Gesture flags.
    currentGesture = Gesture(rawValue: UInt32(GetGestureDetected()))
    touchPosition = GetTouchPosition(0)

    if CheckCollisionPointRec(touchPosition, touchArea) && (currentGesture != Gesture.none) {
        if currentGesture != lastGesture {
            // Store gesture string
            switch currentGesture {
                case .tap: gestureStrings[gesturesCount] = "GESTURE TAP"
                case .doubletap: gestureStrings[gesturesCount] = "GESTURE DOUBLETAP"
                case .hold: gestureStrings[gesturesCount] = "GESTURE HOLD"
                case .drag: gestureStrings[gesturesCount] = "GESTURE DRAG"
                case .swipeRight: gestureStrings[gesturesCount] = "GESTURE SWIPE RIGHT"
                case .swipeLeft: gestureStrings[gesturesCount] = "GESTURE SWIPE LEFT"
                case .swipeUp: gestureStrings[gesturesCount] = "GESTURE SWIPE UP"
                case .swipeDown: gestureStrings[gesturesCount] = "GESTURE SWIPE DOWN"
                case .pinchIn: gestureStrings[gesturesCount] = "GESTURE PINCH IN"
                case .pinchOut: gestureStrings[gesturesCount] = "GESTURE PINCH OUT"
                default: break
            }

            gesturesCount += 1

            // Reset gestures strings
            if gesturesCount >= MAX_GESTURE_STRINGS {
                for i in 0..<MAX_GESTURE_STRINGS { gestureStrings[i] = "" }

                gesturesCount = 0
            }
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawRectangleRec(touchArea, .gray)
        DrawRectangle(225, 15, screenWidth - 240, screenHeight - 30, .rayWhite)

        DrawText("GESTURES TEST AREA", screenWidth - 270, screenHeight - 40, 20, Fade(.gray, 0.5))

        for i in 0..<gesturesCount {
            if i%2 == 0 { DrawRectangle(10, 30 + 20*i, 200, 20, Fade(.lightGray, 0.5)) }
            else { DrawRectangle(10, 30 + 20*i, 200, 20, Fade(.lightGray, 0.3)) }

            if i < gesturesCount - 1 { DrawText(gestureStrings[i], 35, 36 + 20*i, 10, .darkGray) }
            else { DrawText(gestureStrings[i], 35, 36 + 20*i, 10, .maroon) }
        }

        DrawRectangleLines(10, 29, 200, screenHeight - 50, .gray)
        DrawText("DETECTED GESTURES", 50, 15, 10, .gray)

        if currentGesture != Gesture.none { DrawCircleV(touchPosition, 30, .maroon) }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
