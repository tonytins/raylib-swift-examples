/*******************************************************************************************
*
*   raylib [shapes] example - digital clock
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.6
*
*   Example contributed by Hamza RAHAL (@hmz-rhl) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Hamza RAHAL (@hmz-rhl) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_digital_clock.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

// Foundation for time() and localtime(), which C gets from time.h, and cos() and sin().
import Foundation
import Raylib

let CLOCK_ANALOG = 0
let CLOCK_DIGITAL = 1

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Clock hand type
struct ClockHand {
    var value = 0              // Time value

    // Visual elements
    var angle: Float = 0       // Hand angle
    var length = 0             // Hand length
    var thickness = 0          // Hand thickness
    var color = Color.blank    // Hand color
}

// Clock hands
struct Clock {
    var second = ClockHand()   // Clock hand for seconds
    var minute = ClockHand()   // Clock hand for minutes
    var hour = ClockHand()     // Clock hand for hours
}

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Update clock time
// C takes a pointer to the clock; inout lets the function change the caller's clock.
func UpdateClock(_ clock: inout Clock) {
    var rawtime = time(nil)
    // localtime() returns a pointer, which C reads with ->; pointee copies the struct it points to.
    let timeinfo = localtime(&rawtime).pointee

    // Updating time data
    clock.second.value = Int(timeinfo.tm_sec)
    clock.minute.value = Int(timeinfo.tm_min)
    clock.hour.value = Int(timeinfo.tm_hour)

    clock.hour.angle = Float(timeinfo.tm_hour%12)*180.0/6.0
    clock.hour.angle += Float(timeinfo.tm_min%60)*30/60.0
    clock.hour.angle -= 90

    clock.minute.angle = Float(timeinfo.tm_min%60)*6.0
    clock.minute.angle += Float(timeinfo.tm_sec%60)*6/60.0
    clock.minute.angle -= 90

    clock.second.angle = Float(timeinfo.tm_sec%60)*6.0
    clock.second.angle -= 90
}

// Draw analog clock
// Parameter: position, refers to center position
func DrawClockAnalog(_ clock: Clock, _ position: Vector2) {
    // Draw clock base
    DrawCircleV(position, Float(clock.second.length) + 40.0, .lightGray)
    DrawCircleV(position, 12.0, .gray)

    // Draw clock minutes/seconds lines
    for i in 0..<60 {
        let angle = (6.0*Float(i) - 90.0)*DEG2RAD
        let innerLength = Float(clock.second.length + ((i%5 != 0) ? 10 : 6))
        let outerLength = Float(clock.second.length + 20)

        DrawLineEx(Vector2(x: position.x + innerLength*cos(angle), y: position.y + innerLength*sin(angle)),
            Vector2(x: position.x + outerLength*cos(angle), y: position.y + outerLength*sin(angle)), (i%5 != 0) ? 1.0 : 3.0, .darkGray)

        // Draw seconds numbers
        //DrawText(TextFormat("%02i", i), centerPosition.x + (clock.second.length + 50)*cosf((6.0f*i - 90.0f)*DEG2RAD) - 10/2,
        //    centerPosition.y + (clock.second.length + 50)*sinf((6.0f*i - 90.0f)*DEG2RAD) - 10/2, 10, GRAY);
    }

    // Draw hand seconds
    DrawRectanglePro(Rectangle(x: position.x, y: position.y, width: Float(clock.second.length), height: Float(clock.second.thickness)),
        Vector2(x: 0.0, y: Float(clock.second.thickness)/2.0), clock.second.angle, clock.second.color)

    // Draw hand minutes
    DrawRectanglePro(Rectangle(x: position.x, y: position.y, width: Float(clock.minute.length), height: Float(clock.minute.thickness)),
        Vector2(x: 0.0, y: Float(clock.minute.thickness)/2.0), clock.minute.angle, clock.minute.color)

    // Draw hand hours
    DrawRectanglePro(Rectangle(x: position.x, y: position.y, width: Float(clock.hour.length), height: Float(clock.hour.thickness)),
        Vector2(x: 0.0, y: Float(clock.hour.thickness)/2.0), clock.hour.angle, clock.hour.color)
}

// Draw digital clock
// PARAM: position, refers to top-left corner
func DrawClockDigital(_ clock: Clock, _ position: Vector2) {
    let colorOff = Fade(.lightGray, 0.3)
    let dotColor = (clock.second.value%2 != 0) ? Color.red : colorOff

    // Draw clock using custom 7-segments display (made of shapes)
    DrawDisplayValue(Vector2(x: position.x, y: position.y), clock.hour.value/10, .red, colorOff)
    DrawDisplayValue(Vector2(x: position.x + 120, y: position.y), clock.hour.value%10, .red, colorOff)

    DrawCircle(Int(position.x) + 240, Int(position.y) + 70, 12, dotColor)
    DrawCircle(Int(position.x) + 240, Int(position.y) + 150, 12, dotColor)

    DrawDisplayValue(Vector2(x: position.x + 260, y: position.y), clock.minute.value/10, .red, colorOff)
    DrawDisplayValue(Vector2(x: position.x + 380, y: position.y), clock.minute.value%10, .red, colorOff)

    DrawCircle(Int(position.x) + 500, Int(position.y) + 70, 12, dotColor)
    DrawCircle(Int(position.x) + 500, Int(position.y) + 150, 12, dotColor)

    DrawDisplayValue(Vector2(x: position.x + 520, y: position.y), clock.second.value/10, .red, colorOff)
    DrawDisplayValue(Vector2(x: position.x + 640, y: position.y), clock.second.value%10, .red, colorOff)
}

// Draw 7-segment display with value
func DrawDisplayValue(_ position: Vector2, _ value: Int, _ colorOn: Color, _ colorOff: Color) {
    switch value {
        case 0: Draw7SDisplay(position, 0b00111111, colorOn, colorOff)
        case 1: Draw7SDisplay(position, 0b00000110, colorOn, colorOff)
        case 2: Draw7SDisplay(position, 0b01011011, colorOn, colorOff)
        case 3: Draw7SDisplay(position, 0b01001111, colorOn, colorOff)
        case 4: Draw7SDisplay(position, 0b01100110, colorOn, colorOff)
        case 5: Draw7SDisplay(position, 0b01101101, colorOn, colorOff)
        case 6: Draw7SDisplay(position, 0b01111101, colorOn, colorOff)
        case 7: Draw7SDisplay(position, 0b00000111, colorOn, colorOff)
        case 8: Draw7SDisplay(position, 0b01111111, colorOn, colorOff)
        case 9: Draw7SDisplay(position, 0b01101111, colorOn, colorOff)
        default: break
    }
}

// Draw seven segments display
// Parameter: position, refers to top-left corner of display
// Parameter: segments, defines in binary the segments to be activated
func Draw7SDisplay(_ position: Vector2, _ segments: UInt8, _ colorOn: Color, _ colorOff: Color) {
    let segmentLen = 60
    let segmentThick = 20
    let len = Float(segmentLen), thick = Float(segmentThick)  // For the Float math below
    let offsetYAdjust = thick*0.3  // HACK: Adjust gap space between segment limits

    // Segment A
    DrawDisplaySegment(Vector2(x: position.x + thick + len/2.0, y: position.y + thick),
        segmentLen, segmentThick, false, (segments & 0b00000001 != 0) ? colorOn : colorOff)
    // Segment B
    DrawDisplaySegment(Vector2(x: position.x + thick + len + thick/2.0, y: position.y + 2*thick + len/2.0 - offsetYAdjust),
        segmentLen, segmentThick, true, (segments & 0b00000010 != 0) ? colorOn : colorOff)
    // Segment C
    DrawDisplaySegment(Vector2(x: position.x + thick + len + thick/2.0, y: position.y + 4*thick + len + len/2.0 - 3*offsetYAdjust),
        segmentLen, segmentThick, true, (segments & 0b00000100 != 0) ? colorOn : colorOff)
    // Segment D
    DrawDisplaySegment(Vector2(x: position.x + thick + len/2.0, y: position.y + 5*thick + 2*len - 4*offsetYAdjust),
        segmentLen, segmentThick, false, (segments & 0b00001000 != 0) ? colorOn : colorOff)
    // Segment E
    DrawDisplaySegment(Vector2(x: position.x + thick/2.0, y: position.y + 4*thick + len + len/2.0 - 3*offsetYAdjust),
        segmentLen, segmentThick, true, (segments & 0b00010000 != 0) ? colorOn : colorOff)
    // Segment F
    DrawDisplaySegment(Vector2(x: position.x + thick/2.0, y: position.y + 2*thick + len/2.0 - offsetYAdjust),
        segmentLen, segmentThick, true, (segments & 0b00100000 != 0) ? colorOn : colorOff)
    // Segment G
    DrawDisplaySegment(Vector2(x: position.x + thick + len/2.0, y: position.y + 3*thick + len - 2*offsetYAdjust),
        segmentLen, segmentThick, false, (segments & 0b01000000 != 0) ? colorOn : colorOff)
}

// Draw one 7-segment display segment, horizontal or vertical
func DrawDisplaySegment(_ center: Vector2, _ length: Int, _ thick: Int, _ vertical: Bool, _ color: Color) {
    let length = Float(length), thick = Float(thick)

    if !vertical {
        // Horizontal segment points
        /*
             3___________________________5
            /                             \
           /1             x               6\
           \                               /
            \2___________________________4/
        */
        let segmentPointsH = [
            Vector2(x: center.x - length/2.0 - thick/2.0, y: center.y),  // Point 1
            Vector2(x: center.x - length/2.0, y: center.y + thick/2.0),  // Point 2
            Vector2(x: center.x - length/2.0, y: center.y - thick/2.0),  // Point 3
            Vector2(x: center.x + length/2.0, y: center.y + thick/2.0),  // Point 4
            Vector2(x: center.x + length/2.0, y: center.y - thick/2.0),  // Point 5
            Vector2(x: center.x + length/2.0 + thick/2.0, y: center.y),  // Point 6
        ]

        // A Swift array passes to a C pointer parameter directly.
        DrawTriangleStrip(segmentPointsH, 6, color)
    } else {
        // Vertical segment points
        let segmentPointsV = [
            Vector2(x: center.x, y: center.y - length/2.0 - thick/2.0),  // Point 1
            Vector2(x: center.x - thick/2.0, y: center.y - length/2.0),  // Point 2
            Vector2(x: center.x + thick/2.0, y: center.y - length/2.0),  // Point 3
            Vector2(x: center.x - thick/2.0, y: center.y + length/2.0),  // Point 4
            Vector2(x: center.x + thick/2.0, y: center.y + length/2.0),  // Point 5
            Vector2(x: center.x, y: center.y + length/2 + thick/2.0),    // Point 6
        ]

        DrawTriangleStrip(segmentPointsV, 6, color)
    }
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shapes] example - digital clock")

var clockMode = CLOCK_DIGITAL

// Initialize clock
// NOTE: Includes visual info for anlaog clock
var clock = Clock(
    second: ClockHand(angle: 45, length: 140, thickness: 3, color: .maroon),
    minute: ClockHand(angle: 10, length: 130, thickness: 7, color: .darkGray),
    hour: ClockHand(angle: 0, length: 100, thickness: 7, color: .black)
)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.space) {
        // Toggle clock mode
        if clockMode == CLOCK_DIGITAL { clockMode = CLOCK_ANALOG }
        else if clockMode == CLOCK_ANALOG { clockMode = CLOCK_DIGITAL }
    }

    UpdateClock(&clock)  // Update clock required data: value and angle
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw clock in selected mode
        if clockMode == CLOCK_ANALOG { DrawClockAnalog(clock, Vector2(x: 400, y: 240)) }
        else if clockMode == CLOCK_DIGITAL {
            DrawClockDigital(clock, Vector2(x: 30, y: 60))

            // Draw clock using default raylib font
            // %02i reads a C int, so each value is narrowed to Int32 first
            let clockTime = TextFormat("%02i:%02i:%02i", Int32(clock.hour.value), Int32(clock.minute.value), Int32(clock.second.value))
            DrawText(clockTime, Int(GetScreenWidth())/2 - MeasureText(clockTime, 150)/2, 300, 150, .black)
        }

        DrawText("Press [SPACE] to switch clock mode: \((clockMode == CLOCK_DIGITAL) ? "DIGITAL CLOCK" : "ANALOGUE CLOCK")", 10, 10, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
