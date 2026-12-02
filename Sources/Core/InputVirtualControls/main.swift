/*******************************************************************************************
*
*   raylib [core] example - input virtual controls
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.0, last time updated with raylib 5.0
*
*   Example contributed by GreenSnakeLinux (@GreenSnakeLinux),
*   reviewed by Ramon Santamaria (@raysan5), oblerion (@oblerion) and danilwhale (@danilwhale)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2024-2025 GreenSnakeLinux (@GreenSnakeLinux) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_input_virtual_controls.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// C's PadButton enum: the example stores a loop index in pressedButton and uses -1 for
// none, so plain Int constants fit better than a Swift enum.
let BUTTON_NONE = -1
let BUTTON_UP = 0
let BUTTON_LEFT = 1
let BUTTON_RIGHT = 2
let BUTTON_DOWN = 3
let BUTTON_MAX = 4

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - input virtual controls")

let padPosition = Vector2(x: 100, y: 350)
let buttonRadius: Float = 30

let buttonPositions: [Vector2] = [
    Vector2(x: padPosition.x, y: padPosition.y - buttonRadius*1.5),  // Up
    Vector2(x: padPosition.x - buttonRadius*1.5, y: padPosition.y),  // Left
    Vector2(x: padPosition.x + buttonRadius*1.5, y: padPosition.y),  // Right
    Vector2(x: padPosition.x, y: padPosition.y + buttonRadius*1.5),  // Down
]

let arrowTris: [[Vector2]] = [
    // Up
    [
        Vector2(x: buttonPositions[0].x,     y: buttonPositions[0].y - 12),
        Vector2(x: buttonPositions[0].x - 9, y: buttonPositions[0].y + 9),
        Vector2(x: buttonPositions[0].x + 9, y: buttonPositions[0].y + 9),
    ],
    // Left
    [
        Vector2(x: buttonPositions[1].x + 9,  y: buttonPositions[1].y - 9),
        Vector2(x: buttonPositions[1].x - 12, y: buttonPositions[1].y),
        Vector2(x: buttonPositions[1].x + 9,  y: buttonPositions[1].y + 9),
    ],
    // Right
    [
        Vector2(x: buttonPositions[2].x + 12, y: buttonPositions[2].y),
        Vector2(x: buttonPositions[2].x - 9,  y: buttonPositions[2].y - 9),
        Vector2(x: buttonPositions[2].x - 9,  y: buttonPositions[2].y + 9),
    ],
    // Down
    [
        Vector2(x: buttonPositions[3].x - 9, y: buttonPositions[3].y - 9),
        Vector2(x: buttonPositions[3].x,     y: buttonPositions[3].y + 12),
        Vector2(x: buttonPositions[3].x + 9, y: buttonPositions[3].y - 9),
    ],
]

let buttonLabelColors: [Color] = [
    .yellow,  // Up
    .blue,    // Left
    .red,     // Right
    .green,   // Down
]

var pressedButton = BUTTON_NONE
var inputPosition = Vector2(x: 0, y: 0)

var playerPosition = Vector2(x: Float(screenWidth)/2, y: Float(screenHeight)/2)
var playerSpeed: Float = 75

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //--------------------------------------------------------------------------
    if GetTouchPointCount() > 0 { inputPosition = GetTouchPosition(0) }  // Use touch position
    else { inputPosition = GetMousePosition() }  // Use mouse position

    // Reset pressed button to none
    pressedButton = BUTTON_NONE

    // Make sure user is pressing left mouse button if they're from desktop
    if (GetTouchPointCount() > 0) || ((GetTouchPointCount() == 0) && IsMouseButtonDown(.left)) {
        // Find nearest D-Pad button to the input position
        for i in 0..<BUTTON_MAX {
            let distX: Float = fabsf(buttonPositions[i].x - inputPosition.x)
            let distY: Float = fabsf(buttonPositions[i].y - inputPosition.y)

            if distX + distY < buttonRadius {
                pressedButton = i
                break
            }
        }
    }

    // Move player according to pressed button
    switch pressedButton {
        case BUTTON_UP: playerPosition.y -= playerSpeed*GetFrameTime()
        case BUTTON_LEFT: playerPosition.x -= playerSpeed*GetFrameTime()
        case BUTTON_RIGHT: playerPosition.x += playerSpeed*GetFrameTime()
        case BUTTON_DOWN: playerPosition.y += playerSpeed*GetFrameTime()
        default: break
    }
    //--------------------------------------------------------------------------

    // Draw
    //--------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw world
        DrawCircleV(playerPosition, 50, .maroon)

        // Draw GUI
        for i in 0..<BUTTON_MAX {
            DrawCircleV(buttonPositions[i], buttonRadius, (i == pressedButton) ? Color.darkGray : Color.black)

            DrawTriangle( arrowTris[i][0], arrowTris[i][1], arrowTris[i][2], buttonLabelColors[i] )
        }

        DrawText("move the player with D-Pad buttons", 10, 10, 20, .darkGray)

    EndDrawing()
    //--------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
