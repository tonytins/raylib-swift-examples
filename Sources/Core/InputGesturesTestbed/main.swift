/*******************************************************************************************
*
*   raylib [core] example - input gestures testbed
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 5.0, last time updated with raylib 6.0
*
*   Example contributed by ubkp (@ubkp) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 ubkp (@ubkp)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_input_gestures_testbed.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let GESTURE_LOG_SIZE = 20

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - input gestures testbed")

let messagePosition = Vector2(x: 160, y: 7)

// Last gesture variables definitions
var lastGesture: Gesture = .none
let lastGesturePosition = Vector2(x: 165, y: 130)

// Gesture log variables definitions
// NOTE: The gesture log uses an array (as an inverted circular queue) to store the performed gestures
var gestureLog = Array(repeating: "", count: GESTURE_LOG_SIZE)
// NOTE: The index for the inverted circular queue (moving from last to first direction, then looping around)
var gestureLogIndex = GESTURE_LOG_SIZE
var previousGesture: Gesture = .none

// Log mode values:
// - 0 shows repeated events
// - 1 hides repeated events
// - 2 shows repeated events but hide hold events
// - 3 hides repeated events and hide hold events
var logMode = 1

var gestureColor = Color(r: 0, g: 0, b: 0, a: 255)
let logButton1 = Rectangle(x: 53, y: 7, width: 48, height: 26)
let logButton2 = Rectangle(x: 108, y: 7, width: 36, height: 26)
let gestureLogPosition = Vector2(x: 10, y: 10)

// Protractor variables definitions
let angleLength: Float = 90.0
var currentAngleDegrees: Float = 0.0
var finalVector = Vector2(x: 0.0, y: 0.0)
let protractorPosition = Vector2(x: 266.0, y: 315.0)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //--------------------------------------------------------------------------------------
    // Handle common gestures data
    // Gesture is an option set, so the C example's comparisons with gesture numbers
    // (4 is hold, above 255 is a pinch, and so on) compare its rawValue.
    let currentGesture = GetGestureDetected()
    let currentDragDegrees = GetGestureDragAngle()
    let currentPitchDegrees = GetGesturePinchAngle()
    let touchCount = GetTouchPointCount()

    // Handle last gesture
    if (currentGesture != .none) && (currentGesture != .hold) && (currentGesture != previousGesture) {
        lastGesture = currentGesture  // Filter the meaningful gestures (1, 2, 8 to 512) for the display
    }

    // Handle gesture log
    if IsMouseButtonReleased(.left) {
        if CheckCollisionPointRec(GetMousePosition(), logButton1) {
            switch logMode {
                case 3: logMode = 2
                case 2: logMode = 3
                case 1: logMode = 0
                default: logMode = 1
            }
        } else if CheckCollisionPointRec(GetMousePosition(), logButton2) {
            switch logMode {
                case 3: logMode = 1
                case 2: logMode = 0
                case 1: logMode = 3
                default: logMode = 2
            }
        }
    }

    var fillLog = false  // Gate variable to be used to allow or not the gesture log to be filled
    if currentGesture != .none {
        if logMode == 3 {  // 3 hides repeated events and hide hold events
            if ((currentGesture != .hold) && (currentGesture != previousGesture)) || (currentGesture.rawValue < 3) { fillLog = true }
        } else if logMode == 2 {  // 2 shows repeated events but hide hold events
            if currentGesture != .hold { fillLog = true }
        } else if logMode == 1 {  // 1 hides repeated events
            if currentGesture != previousGesture { fillLog = true }
        } else {  // 0 shows repeated events
            fillLog = true
        }
    }

    if fillLog {  // If one of the conditions from logMode was met, fill the gesture log
        previousGesture = currentGesture
        gestureColor = GetGestureColor(currentGesture)
        if gestureLogIndex <= 0 { gestureLogIndex = GESTURE_LOG_SIZE }
        gestureLogIndex -= 1

        // Copy the gesture respective name to the gesture log array
        gestureLog[gestureLogIndex] = GetGestureName(currentGesture)
    }

    // Handle protractor
    if currentGesture.rawValue > 255 { currentAngleDegrees = currentPitchDegrees }  // Pinch In and Pinch Out
    else if currentGesture.rawValue > 15 { currentAngleDegrees = currentDragDegrees }  // Swipe Right, Swipe Left, Swipe Up and Swipe Down
    else if currentGesture.rawValue > 0 { currentAngleDegrees = 0.0 }  // Tap, Doubletap, Hold and Grab

    let currentAngleRadians: Float = (currentAngleDegrees + 90.0)*PI/180  // Convert the current angle to Radians
    // Calculate the final vector for display
    finalVector = Vector2(x: (angleLength*sinf(currentAngleRadians)) + protractorPosition.x,
        y: (angleLength*cosf(currentAngleRadians)) + protractorPosition.y)

    // Handle touch and mouse pointer points
    // C fills a fixed array of 32 touch positions; this array holds just the ones in use.
    var touchPosition: [Vector2] = []
    var mousePosition = Vector2(x: 0, y: 0)
    if currentGesture != .none {
        if touchCount != 0 {
            for i in 0..<touchCount { touchPosition.append(GetTouchPosition(i)) }  // Fill the touch positions
        } else { mousePosition = GetMousePosition() }
    }
    //--------------------------------------------------------------------------------------

    // Draw
    //--------------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.rayWhite)

        // Draw common elements
        DrawText("*", Int(messagePosition.x) + 5, Int(messagePosition.y) + 5, 10, .black)
        DrawText("Example optimized for Web/HTML5\non Smartphones with Touch Screen.", Int(messagePosition.x) + 15, Int(messagePosition.y) + 5, 10, .black)
        DrawText("*", Int(messagePosition.x) + 5, Int(messagePosition.y) + 35, 10, .black)
        DrawText("While running on Desktop Web Browsers,\ninspect and turn on Touch Emulation.", Int(messagePosition.x) + 15, Int(messagePosition.y) + 35, 10, .black)

        // Draw last gesture
        DrawText("Last gesture", Int(lastGesturePosition.x) + 33, Int(lastGesturePosition.y) - 47, 20, .black)
        DrawText("Swipe         Tap       Pinch  Touch", Int(lastGesturePosition.x) + 17, Int(lastGesturePosition.y) - 18, 10, .black)
        DrawRectangle(Int(lastGesturePosition.x) + 20, Int(lastGesturePosition.y), 20, 20, lastGesture == .swipeUp ? .red : .lightGray)
        DrawRectangle(Int(lastGesturePosition.x), Int(lastGesturePosition.y) + 20, 20, 20, lastGesture == .swipeLeft ? .red : .lightGray)
        DrawRectangle(Int(lastGesturePosition.x) + 40, Int(lastGesturePosition.y) + 20, 20, 20, lastGesture == .swipeRight ? .red : .lightGray)
        DrawRectangle(Int(lastGesturePosition.x) + 20, Int(lastGesturePosition.y) + 40, 20, 20, lastGesture == .swipeDown ? .red : .lightGray)
        DrawCircle(Int(lastGesturePosition.x) + 80, Int(lastGesturePosition.y) + 16, 10, lastGesture == .tap ? .blue : .lightGray)
        DrawRing(Vector2(x: lastGesturePosition.x + 103, y: lastGesturePosition.y + 16), 6.0, 11.0, 0.0, 360.0, 0, lastGesture == .drag ? .lime : .lightGray)
        DrawCircle(Int(lastGesturePosition.x) + 80, Int(lastGesturePosition.y) + 43, 10, lastGesture == .doubletap ? .skyBlue : .lightGray)
        DrawCircle(Int(lastGesturePosition.x) + 103, Int(lastGesturePosition.y) + 43, 10, lastGesture == .doubletap ? .skyBlue : .lightGray)
        DrawTriangle(Vector2(x: lastGesturePosition.x + 122, y: lastGesturePosition.y + 16), Vector2(x: lastGesturePosition.x + 137, y: lastGesturePosition.y + 26), Vector2(x: lastGesturePosition.x + 137, y: lastGesturePosition.y + 6), lastGesture == .pinchOut ? .orange : .lightGray)
        DrawTriangle(Vector2(x: lastGesturePosition.x + 147, y: lastGesturePosition.y + 6), Vector2(x: lastGesturePosition.x + 147, y: lastGesturePosition.y + 26), Vector2(x: lastGesturePosition.x + 162, y: lastGesturePosition.y + 16), lastGesture == .pinchOut ? .orange : .lightGray)
        DrawTriangle(Vector2(x: lastGesturePosition.x + 125, y: lastGesturePosition.y + 33), Vector2(x: lastGesturePosition.x + 125, y: lastGesturePosition.y + 53), Vector2(x: lastGesturePosition.x + 140, y: lastGesturePosition.y + 43), lastGesture == .pinchIn ? .violet : .lightGray)
        DrawTriangle(Vector2(x: lastGesturePosition.x + 144, y: lastGesturePosition.y + 43), Vector2(x: lastGesturePosition.x + 159, y: lastGesturePosition.y + 53), Vector2(x: lastGesturePosition.x + 159, y: lastGesturePosition.y + 33), lastGesture == .pinchIn ? .violet : .lightGray)
        for i in 0..<4 { DrawCircle(Int(lastGesturePosition.x) + 180, Int(lastGesturePosition.y) + 7 + i*15, 5, touchCount <= i ? .lightGray : gestureColor) }

        // Draw gesture log
        DrawText("Log", Int(gestureLogPosition.x), Int(gestureLogPosition.y), 20, .black)

        // Loop in both directions to print the gesture log array in the inverted order (and looping around if the index started somewhere in the middle)
        for i in 0..<GESTURE_LOG_SIZE {
            let ii = (gestureLogIndex + i)%GESTURE_LOG_SIZE
            DrawText(gestureLog[ii], Int(gestureLogPosition.x), Int(gestureLogPosition.y) + 410 - i*20, 20, i == 0 ? gestureColor : .lightGray)
        }
        let logButton1Color: Color
        let logButton2Color: Color
        switch logMode {
            case 3: logButton1Color = .maroon; logButton2Color = .maroon
            case 2: logButton1Color = .gray; logButton2Color = .maroon
            case 1: logButton1Color = .maroon; logButton2Color = .gray
            default: logButton1Color = .gray; logButton2Color = .gray
        }
        DrawRectangleRec(logButton1, logButton1Color)
        DrawText("Hide", Int(logButton1.x) + 7, Int(logButton1.y) + 3, 10, .white)
        DrawText("Repeat", Int(logButton1.x) + 7, Int(logButton1.y) + 13, 10, .white)
        DrawRectangleRec(logButton2, logButton2Color)
        DrawText("Hide", Int(logButton1.x) + 62, Int(logButton1.y) + 3, 10, .white)
        DrawText("Hold", Int(logButton1.x) + 62, Int(logButton1.y) + 13, 10, .white)

        // Draw protractor
        DrawText("Angle", Int(protractorPosition.x) + 55, Int(protractorPosition.y) + 76, 10, .black)
        // Cut the angle to two decimals, as C does with TextFindIndex() and TextSubtext()
        let angleString = TextFormat("%f", currentAngleDegrees)
        let angleStringTrim = angleString.firstIndex(of: ".").map { dot in
            String(angleString[..<(angleString.index(dot, offsetBy: 3, limitedBy: angleString.endIndex) ?? angleString.endIndex)])
        } ?? angleString
        DrawText(angleStringTrim, Int(protractorPosition.x) + 55, Int(protractorPosition.y) + 92, 20, gestureColor)
        DrawCircleV(protractorPosition, 80.0, .white)
        DrawLineEx(Vector2(x: protractorPosition.x - 90, y: protractorPosition.y), Vector2(x: protractorPosition.x + 90, y: protractorPosition.y), 3.0, .lightGray)
        DrawLineEx(Vector2(x: protractorPosition.x, y: protractorPosition.y - 90), Vector2(x: protractorPosition.x, y: protractorPosition.y + 90), 3.0, .lightGray)
        DrawLineEx(Vector2(x: protractorPosition.x - 80, y: protractorPosition.y - 45), Vector2(x: protractorPosition.x + 80, y: protractorPosition.y + 45), 3.0, .green)
        DrawLineEx(Vector2(x: protractorPosition.x - 80, y: protractorPosition.y + 45), Vector2(x: protractorPosition.x + 80, y: protractorPosition.y - 45), 3.0, .green)
        DrawText("0", Int(protractorPosition.x) + 96, Int(protractorPosition.y) - 9, 20, .black)
        DrawText("30", Int(protractorPosition.x) + 74, Int(protractorPosition.y) - 68, 20, .black)
        DrawText("90", Int(protractorPosition.x) - 11, Int(protractorPosition.y) - 110, 20, .black)
        DrawText("150", Int(protractorPosition.x) - 100, Int(protractorPosition.y) - 68, 20, .black)
        DrawText("180", Int(protractorPosition.x) - 124, Int(protractorPosition.y) - 9, 20, .black)
        DrawText("210", Int(protractorPosition.x) - 100, Int(protractorPosition.y) + 50, 20, .black)
        DrawText("270", Int(protractorPosition.x) - 18, Int(protractorPosition.y) + 92, 20, .black)
        DrawText("330", Int(protractorPosition.x) + 72, Int(protractorPosition.y) + 50, 20, .black)
        if currentAngleDegrees != 0.0 { DrawLineEx(protractorPosition, finalVector, 3.0, gestureColor) }

        // Draw touch and mouse pointer points
        if currentGesture != .none {
            if touchCount != 0 {
                for position in touchPosition {
                    DrawCircleV(position, 50.0, Fade(gestureColor, 0.5))
                    DrawCircleV(position, 5.0, gestureColor)
                }

                if touchCount == 2 { DrawLineEx(touchPosition[0], touchPosition[1], (currentGesture == .pinchOut) ? 8.0 : 12.0, gestureColor) }
            } else {
                DrawCircleV(mousePosition, 35.0, Fade(gestureColor, 0.5))
                DrawCircleV(mousePosition, 5.0, gestureColor)
            }
        }

    EndDrawing()
    //--------------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Get text string for gesture value
func GetGestureName(_ gesture: Gesture) -> String {
    switch gesture {
        case .none: return "None"
        case .tap: return "Tap"
        case .doubletap: return "Double Tap"
        case .hold: return "Hold"
        case .drag: return "Drag"
        case .swipeRight: return "Swipe Right"
        case .swipeLeft: return "Swipe Left"
        case .swipeUp: return "Swipe Up"
        case .swipeDown: return "Swipe Down"
        case .pinchIn: return "Pinch In"
        case .pinchOut: return "Pinch Out"
        default: return "Unknown"
    }
}

// Get color for gesture value
func GetGestureColor(_ gesture: Gesture) -> Color {
    switch gesture {
        case .none: return .black
        case .tap: return .blue
        case .doubletap: return .skyBlue
        case .hold: return .black
        case .drag: return .lime
        case .swipeRight: return .red
        case .swipeLeft: return .red
        case .swipeUp: return .red
        case .swipeDown: return .red
        case .pinchIn: return .violet
        case .pinchOut: return .orange
        default: return .black
    }
}
