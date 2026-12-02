/*******************************************************************************************
*
*   raylib [core] example - input actions
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.6
*
*   Example contributed by Jett (@JettMonstersGoBoom) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Jett (@JettMonstersGoBoom)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_input_actions.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

// Simple example for decoding input as actions, allowing remapping of input to different keys or gamepad buttons
// For example instead of using `IsKeyDown(KEY_LEFT)`, you can use `IsActionDown(ACTION_LEFT)`
// which can be reassigned to e.g. KEY_A and also assigned to a gamepad button. the action will trigger with either gamepad or keys

import Raylib

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// C's NO_ACTION and MAX_ACTION only bound the array and guard the index. A Swift enum can't
// hold anything else, so CaseIterable's count does that job instead.
enum ActionType: Int, CaseIterable {
    case up
    case down
    case left
    case right
    case fire
}

// Key and button inputs. C stores them as ints; the Swift types let the calls below take
// them directly.
struct ActionInput {
    var key: KeyboardKey = .null
    var button: GamepadButton = .unknown
}

//----------------------------------------------------------------------------------
// Global Variables Definition
//----------------------------------------------------------------------------------
var gamepadIndex = 0  // Gamepad default index
var actionInputs = Array(repeating: ActionInput(), count: ActionType.allCases.count)

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Top-level variables in main.swift belong to the main actor in Swift 6, so functions that
// use them are marked @MainActor too.
// Check action key/button pressed
// NOTE: Combines key pressed and gamepad button pressed in one action
@MainActor func IsActionPressed(_ action: ActionType) -> Bool {
    IsKeyPressed(actionInputs[action.rawValue].key) || IsGamepadButtonPressed(gamepadIndex, actionInputs[action.rawValue].button)
}

// Check action key/button released
// NOTE: Combines key released and gamepad button released in one action
@MainActor func IsActionReleased(_ action: ActionType) -> Bool {
    IsKeyReleased(actionInputs[action.rawValue].key) || IsGamepadButtonReleased(gamepadIndex, actionInputs[action.rawValue].button)
}

// Check action key/button down
// NOTE: Combines key down and gamepad button down in one action
@MainActor func IsActionDown(_ action: ActionType) -> Bool {
    IsKeyDown(actionInputs[action.rawValue].key) || IsGamepadButtonDown(gamepadIndex, actionInputs[action.rawValue].button)
}

// Set the "default" keyset
// NOTE: Here WASD and gamepad buttons on the left side for movement
@MainActor func SetActionsDefault() {
    actionInputs[ActionType.up.rawValue].key = .w
    actionInputs[ActionType.down.rawValue].key = .s
    actionInputs[ActionType.left.rawValue].key = .a
    actionInputs[ActionType.right.rawValue].key = .d
    actionInputs[ActionType.fire.rawValue].key = .space

    actionInputs[ActionType.up.rawValue].button = .leftFaceUp
    actionInputs[ActionType.down.rawValue].button = .leftFaceDown
    actionInputs[ActionType.left.rawValue].button = .leftFaceLeft
    actionInputs[ActionType.right.rawValue].button = .leftFaceRight
    actionInputs[ActionType.fire.rawValue].button = .rightFaceDown
}

// Set the "alternate" keyset
// NOTE: Here cursor keys and gamepad buttons on the right side for movement
@MainActor func SetActionsCursor() {
    actionInputs[ActionType.up.rawValue].key = .up
    actionInputs[ActionType.down.rawValue].key = .down
    actionInputs[ActionType.left.rawValue].key = .left
    actionInputs[ActionType.right.rawValue].key = .right
    actionInputs[ActionType.fire.rawValue].key = .space

    actionInputs[ActionType.up.rawValue].button = .rightFaceUp
    actionInputs[ActionType.down.rawValue].button = .rightFaceDown
    actionInputs[ActionType.left.rawValue].button = .rightFaceLeft
    actionInputs[ActionType.right.rawValue].button = .rightFaceRight
    actionInputs[ActionType.fire.rawValue].button = .leftFaceDown
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - input actions")

// Set default actions
var actionSet = 0
SetActionsDefault()
var releaseAction = false

var position = Vector2(x: 400.0, y: 200.0)
let size = Vector2(x: 40.0, y: 40.0)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    gamepadIndex = 0  //  Set gamepad being checked

    if IsActionDown(.up) { position.y -= 2 }
    if IsActionDown(.down) { position.y += 2 }
    if IsActionDown(.left) { position.x -= 2 }
    if IsActionDown(.right) { position.x += 2 }
    if IsActionPressed(.fire) {
        position.x = (Float(screenWidth) - size.x)/2
        position.y = (Float(screenHeight) - size.y)/2
    }

    // Register release action for one frame
    releaseAction = false
    if IsActionReleased(.fire) { releaseAction = true }

    // Switch control scheme by pressing TAB
    if IsKeyPressed(.tab) {
        actionSet = actionSet == 0 ? 1 : 0  // C flips the char with !
        if actionSet == 0 { SetActionsDefault() }
        else { SetActionsCursor() }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.gray)

        DrawRectangleV(position, size, releaseAction ? Color.blue : Color.red)

        DrawText((actionSet == 0) ? "Current input set: WASD (default)" : "Current input set: Arrow keys", 10, 10, 20, .white)
        DrawText("Use TAB key to toggles Actions keyset", 10, 50, 20, .green)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
