/*******************************************************************************************
*
*   raylib [core] example - keyboard testbed
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   NOTE: raylib defined keys refer to ENG-US Keyboard layout,
*   mapping to other layouts is up to the user
*
*   Example originally created with raylib 5.6, last time updated with raylib 5.6
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2026 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_keyboard_testbed.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let KEY_REC_SPACING: Float = 4  // Space in pixels between key rectangles

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
// Get keyboard keycode as text (US keyboard)
// NOTE: Mapping for other keyboard layouts can be done here
func GetKeyText(_ key: KeyboardKey) -> String {
    switch key {
        case .apostrophe: return "'"  // Key: '
        case .comma: return ","  // Key: ,
        case .minus: return "-"  // Key: -
        case .period: return "."  // Key: .
        case .slash: return "/"  // Key: /
        case .zero: return "0"  // Key: 0
        case .one: return "1"  // Key: 1
        case .two: return "2"  // Key: 2
        case .three: return "3"  // Key: 3
        case .four: return "4"  // Key: 4
        case .five: return "5"  // Key: 5
        case .six: return "6"  // Key: 6
        case .seven: return "7"  // Key: 7
        case .eight: return "8"  // Key: 8
        case .nine: return "9"  // Key: 9
        case .semicolon: return ";"  // Key: ;
        case .equal: return "="  // Key: =
        case .a: return "A"  // Key: A | a
        case .b: return "B"  // Key: B | b
        case .c: return "C"  // Key: C | c
        case .d: return "D"  // Key: D | d
        case .e: return "E"  // Key: E | e
        case .f: return "F"  // Key: F | f
        case .g: return "G"  // Key: G | g
        case .h: return "H"  // Key: H | h
        case .i: return "I"  // Key: I | i
        case .j: return "J"  // Key: J | j
        case .k: return "K"  // Key: K | k
        case .l: return "L"  // Key: L | l
        case .m: return "M"  // Key: M | m
        case .n: return "N"  // Key: N | n
        case .o: return "O"  // Key: O | o
        case .p: return "P"  // Key: P | p
        case .q: return "Q"  // Key: Q | q
        case .r: return "R"  // Key: R | r
        case .s: return "S"  // Key: S | s
        case .t: return "T"  // Key: T | t
        case .u: return "U"  // Key: U | u
        case .v: return "V"  // Key: V | v
        case .w: return "W"  // Key: W | w
        case .x: return "X"  // Key: X | x
        case .y: return "Y"  // Key: Y | y
        case .z: return "Z"  // Key: Z | z
        case .leftBracket: return "["  // Key: [
        case .backslash: return "\\"  // Key: '\'
        case .rightBracket: return "]"  // Key: ]
        case .grave: return "`"  // Key: `
        case .space: return "SPACE"  // Key: Space
        case .escape: return "ESC"  // Key: Esc
        case .enter: return "ENTER"  // Key: Enter
        case .tab: return "TAB"  // Key: Tab
        case .backspace: return "BACK"  // Key: Backspace
        case .insert: return "INS"  // Key: Ins
        case .delete: return "DEL"  // Key: Del
        case .right: return "RIGHT"  // Key: Cursor right
        case .left: return "LEFT"  // Key: Cursor left
        case .down: return "DOWN"  // Key: Cursor down
        case .up: return "UP"  // Key: Cursor up
        case .pageUp: return "PGUP"  // Key: Page up
        case .pageDown: return "PGDOWN"  // Key: Page down
        case .home: return "HOME"  // Key: Home
        case .end: return "END"  // Key: End
        case .capsLock: return "CAPS"  // Key: Caps lock
        case .scrollLock: return "LOCK"  // Key: Scroll down
        case .numLock: return "NUMLOCK"  // Key: Num lock
        case .printScreen: return "PRINTSCR"  // Key: Print screen
        case .pause: return "PAUSE"  // Key: Pause
        case .f1: return "F1"  // Key: F1
        case .f2: return "F2"  // Key: F2
        case .f3: return "F3"  // Key: F3
        case .f4: return "F4"  // Key: F4
        case .f5: return "F5"  // Key: F5
        case .f6: return "F6"  // Key: F6
        case .f7: return "F7"  // Key: F7
        case .f8: return "F8"  // Key: F8
        case .f9: return "F9"  // Key: F9
        case .f10: return "F10"  // Key: F10
        case .f11: return "F11"  // Key: F11
        case .f12: return "F12"  // Key: F12
        case .leftShift: return "LSHIFT"  // Key: Shift left
        case .leftControl: return "LCTRL"  // Key: Control left
        case .leftAlt: return "LALT"  // Key: Alt left
        case .leftSuper: return "WIN"  // Key: Super left
        case .rightShift: return "RSHIFT"  // Key: Shift right
        case .rightControl: return "RCTRL"  // Key: Control right
        case .rightAlt: return "ALTGR"  // Key: Alt right
        case .rightSuper: return "RSUPER"  // Key: Super right
        case .kbMenu: return "KBMENU"  // Key: KB menu
        case .kp0: return "KP0"  // Key: Keypad 0
        case .kp1: return "KP1"  // Key: Keypad 1
        case .kp2: return "KP2"  // Key: Keypad 2
        case .kp3: return "KP3"  // Key: Keypad 3
        case .kp4: return "KP4"  // Key: Keypad 4
        case .kp5: return "KP5"  // Key: Keypad 5
        case .kp6: return "KP6"  // Key: Keypad 6
        case .kp7: return "KP7"  // Key: Keypad 7
        case .kp8: return "KP8"  // Key: Keypad 8
        case .kp9: return "KP9"  // Key: Keypad 9
        case .kpDecimal: return "KPDEC"  // Key: Keypad .
        case .kpDivide: return "KPDIV"  // Key: Keypad /
        case .kpMultiply: return "KPMUL"  // Key: Keypad *
        case .kpSubtract: return "KPSUB"  // Key: Keypad -
        case .kpAdd: return "KPADD"  // Key: Keypad +
        case .kpEnter: return "KPENTER"  // Key: Keypad Enter
        case .kpEqual: return "KPEQU"  // Key: Keypad =
        default: return ""
    }
}

// Draw keyboard key
func GuiKeyboardKey(_ bounds: Rectangle, _ key: KeyboardKey) {
    if key == .null { DrawRectangleLinesEx(bounds, 2.0, .lightGray) }
    else {
        if IsKeyDown(key) {
            DrawRectangleLinesEx(bounds, 2.0, .maroon)
            DrawText(GetKeyText(key), Int(bounds.x + 4), Int(bounds.y + 4), 10, .maroon)
        } else {
            DrawRectangleLinesEx(bounds, 2.0, .darkGray)
            DrawText(GetKeyText(key), Int(bounds.x + 4), Int(bounds.y + 4), 10, .darkGray)
        }
    }

    if CheckCollisionPointRec(GetMousePosition(), bounds) {
        DrawRectangleRec(bounds, Fade(.red, 0.2))
        DrawRectangleLinesEx(bounds, 3.0, .red)
    }
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - keyboard testbed")
SetExitKey(.null)  // Avoid exit on KEY_ESCAPE

// C keeps the keys as ints. They're KeyboardKey here, so IsKeyDown() takes them directly;
// 162 has no name in raylib, and KeyboardKey(rawValue:) accepts any C enum value.
// Keyboard line 01
var line01KeyWidths = Array(repeating: 45, count: 15)
line01KeyWidths[13] = 62  // PRINTSCREEN
let line01Keys: [KeyboardKey] = [
    .escape, .f1, .f2, .f3, .f4, .f5, .f6, .f7, .f8, .f9, .f10, .f11, .f12, .printScreen,
    .pause,
]

// Keyboard line 02
var line02KeyWidths = Array(repeating: 45, count: 15)
line02KeyWidths[0] = 25  // GRAVE
line02KeyWidths[13] = 82  // BACKSPACE
let line02Keys: [KeyboardKey] = [
    .grave, .one, .two, .three, .four, .five, .six, .seven, .eight, .nine, .zero, .minus,
    .equal, .backspace, .delete,
]

// Keyboard line 03
var line03KeyWidths = Array(repeating: 45, count: 15)
line03KeyWidths[0] = 50  // TAB
line03KeyWidths[13] = 57  // BACKSLASH
let line03Keys: [KeyboardKey] = [
    .tab, .q, .w, .e, .r, .t, .y, .u, .i, .o, .p, .leftBracket, .rightBracket, .backslash,
    .insert,
]

// Keyboard line 04
var line04KeyWidths = Array(repeating: 45, count: 14)
line04KeyWidths[0] = 68  // CAPS
line04KeyWidths[12] = 88  // ENTER
let line04Keys: [KeyboardKey] = [
    .capsLock, .a, .s, .d, .f, .g, .h, .j, .k, .l, .semicolon, .apostrophe, .enter, .pageUp,
]

// Keyboard line 05
var line05KeyWidths = Array(repeating: 45, count: 14)
line05KeyWidths[0] = 80  // LSHIFT
line05KeyWidths[11] = 76  // RSHIFT
let line05Keys: [KeyboardKey] = [
    .leftShift, .z, .x, .c, .v, .b, .n, .m, .comma, .period, .slash, .rightShift, .up,
    .pageDown,
]

// Keyboard line 06
var line06KeyWidths = Array(repeating: 45, count: 11)
line06KeyWidths[0] = 80  // LCTRL
line06KeyWidths[3] = 208  // SPACE
line06KeyWidths[7] = 60  // RCTRL
let line06Keys: [KeyboardKey] = [
    .leftControl, .leftSuper, .leftAlt, .space, .rightAlt, KeyboardKey(rawValue: 162)!, .null,
    .rightControl, .left, .down, .right,
]
let keyboardOffset = Vector2(x: 26, y: 80)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // C logs these with TraceLog(), a variadic C function, which Swift can't call. print()
    // writes the same line, without honoring SetTraceLogLevel().
    let key = GetKeyPressed()  // Get pressed keycode
    if key > 0 { print("INFO: KEYBOARD TESTBED: KEY PRESSED:    \(key)") }

    let ch = GetCharPressed()  // Get pressed char for text input, using OS mapping
    if ch > 0 { print("INFO: KEYBOARD TESTBED: CHAR PRESSED:   \(Unicode.Scalar(UInt32(ch)).map { String($0) } ?? "?") (\(ch))") }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("KEYBOARD LAYOUT: ENG-US", 26, 38, 20, .lightGray)

        // C declares recOffsetX in each for loop's header; Swift resets one variable instead.
        var recOffsetX = 0

        // Keyboard line 01 - 15 keys
        // ESC, F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11, F12, IMP, CLOSE
        recOffsetX = 0
        for i in 0..<15 {
            GuiKeyboardKey(Rectangle(x: keyboardOffset.x + Float(recOffsetX), y: keyboardOffset.y, width: Float(line01KeyWidths[i]), height: 30.0), line01Keys[i])
            recOffsetX += line01KeyWidths[i] + Int(KEY_REC_SPACING)
        }

        // Keyboard line 02 - 15 keys
        // `, 1, 2, 3, 4, 5, 6, 7, 8, 9, 0, -, =, BACKSPACE, DEL
        recOffsetX = 0
        for i in 0..<15 {
            GuiKeyboardKey(Rectangle(x: keyboardOffset.x + Float(recOffsetX), y: keyboardOffset.y + 30 + KEY_REC_SPACING, width: Float(line02KeyWidths[i]), height: 38.0), line02Keys[i])
            recOffsetX += line02KeyWidths[i] + Int(KEY_REC_SPACING)
        }

        // Keyboard line 03 - 15 keys
        // TAB, Q, W, E, R, T, Y, U, I, O, P, [, ], \, INS
        recOffsetX = 0
        for i in 0..<15 {
            GuiKeyboardKey(Rectangle(x: keyboardOffset.x + Float(recOffsetX), y: keyboardOffset.y + 30 + 38 + KEY_REC_SPACING*2, width: Float(line03KeyWidths[i]), height: 38.0), line03Keys[i])
            recOffsetX += line03KeyWidths[i] + Int(KEY_REC_SPACING)
        }

        // Keyboard line 04 - 14 keys
        // MAYUS, A, S, D, F, G, H, J, K, L, ;, ', ENTER, REPAG
        recOffsetX = 0
        for i in 0..<14 {
            GuiKeyboardKey(Rectangle(x: keyboardOffset.x + Float(recOffsetX), y: keyboardOffset.y + 30 + 38*2 + KEY_REC_SPACING*3, width: Float(line04KeyWidths[i]), height: 38.0), line04Keys[i])
            recOffsetX += line04KeyWidths[i] + Int(KEY_REC_SPACING)
        }

        // Keyboard line 05 - 14 keys
        // LSHIFT, Z, X, C, V, B, N, M, ,, ., /, RSHIFT, UP, AVPAG
        recOffsetX = 0
        for i in 0..<14 {
            GuiKeyboardKey(Rectangle(x: keyboardOffset.x + Float(recOffsetX), y: keyboardOffset.y + 30 + 38*3 + KEY_REC_SPACING*4, width: Float(line05KeyWidths[i]), height: 38.0), line05Keys[i])
            recOffsetX += line05KeyWidths[i] + Int(KEY_REC_SPACING)
        }

        // Keyboard line 06 - 11 keys
        // LCTRL, WIN, LALT, SPACE, ALTGR, \, FN, RCTRL, LEFT, DOWN, RIGHT
        recOffsetX = 0
        for i in 0..<11 {
            GuiKeyboardKey(Rectangle(x: keyboardOffset.x + Float(recOffsetX), y: keyboardOffset.y + 30 + 38*4 + KEY_REC_SPACING*5, width: Float(line06KeyWidths[i]), height: 38.0), line06Keys[i])
            recOffsetX += line06KeyWidths[i] + Int(KEY_REC_SPACING)
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
