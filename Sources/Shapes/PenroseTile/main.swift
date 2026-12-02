/*******************************************************************************************
*
*   raylib [shapes] example - penrose tile
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 6.0
*   Based on: https://processing.org/examples/penrosetile.html
*
*   Example contributed by David Buzatto (@davidbuzatto) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 David Buzatto (@davidbuzatto)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_penrose_tile.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let STR_MAX_SIZE = 10000
let TURTLE_STACK_MAX_SIZE = 50

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
struct TurtleState {
    var origin = Vector2()
    var angle: Float = 0
}

// The production is an array of characters, so steps can be read by index as in C.
struct PenroseLSystem {
    var steps = 0
    var production: [Character] = []
    let ruleW = Array("YF++ZF4-XF[-YF4-WF]++")
    let ruleX = Array("+YF--ZF[3-WF--XF]+")
    let ruleY = Array("-WF++XF[+++YF++ZF]-")
    let ruleZ = Array("--YF++++WF[+ZF++++XF]--XF")
    var drawLength: Float = 0
    var theta: Float = 36.0  // Degrees
}

//----------------------------------------------------------------------------------
// Global Variables Definition
//----------------------------------------------------------------------------------
var turtleStack: [TurtleState] = []

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Top-level variables in main.swift belong to the main actor in Swift 6, so functions that
// use them are marked @MainActor too.
//
// C's stack is a fixed array with a top index; a Swift array's append() and popLast() do
// the same, and C's size limit is kept. C warns with TraceLog(), a variadic C function,
// which Swift can't call, so print() writes the same line.

// Push turtle state for next step
@MainActor
func PushTurtleState(_ state: TurtleState) {
    if turtleStack.count < TURTLE_STACK_MAX_SIZE { turtleStack.append(state) }
    else { print("WARNING: TURTLE STACK OVERFLOW!") }
}

// Pop turtle state step
@MainActor
func PopTurtleState() -> TurtleState {
    if let state = turtleStack.popLast() { return state }
    else { print("WARNING: TURTLE STACK UNDERFLOW!") }

    return TurtleState()
}

// Create a new penrose tile structure
func CreatePenroseLSystem(_ drawLength: Float) -> PenroseLSystem {
    // C allocates STR_MAX_SIZE bytes for the production and copies the axiom in; a Swift
    // array sizes itself.
    var ls = PenroseLSystem()
    ls.drawLength = drawLength
    ls.production = Array("[X]++[X]++[X]++[X]++[X]")

    return ls
}

// Build next penrose step
// C takes a pointer to the system; inout lets the function change the caller's system.
func BuildProductionStep(_ ls: inout PenroseLSystem) {
    var newProduction: [Character] = []

    for step in ls.production {
        // C builds into a buffer of STR_MAX_SIZE bytes, so a rule that doesn't fit is cut
        // off. That's kept here so the tiling matches.
        let remainingSpace = STR_MAX_SIZE - newProduction.count - 1
        switch step {
            case "W": newProduction += ls.ruleW.prefix(remainingSpace)
            case "X": newProduction += ls.ruleX.prefix(remainingSpace)
            case "Y": newProduction += ls.ruleY.prefix(remainingSpace)
            case "Z": newProduction += ls.ruleZ.prefix(remainingSpace)
            default:
                if step != "F" { newProduction.append(step) }
        }
    }

    ls.drawLength *= 0.5
    ls.production = newProduction
}

// Draw penrose tile lines
@MainActor
func DrawPenroseLSystem(_ ls: inout PenroseLSystem) {
    let screenCenter = Vector2(x: Float(GetScreenWidth())/2.0, y: Float(GetScreenHeight())/2.0)

    var turtle = TurtleState(origin: Vector2(), angle: -90.0)

    var repeats = 1
    let productionLength = ls.production.count
    ls.steps += 12

    if ls.steps > productionLength { ls.steps = productionLength }

    for i in 0..<ls.steps {
        let step = ls.production[i]
        if step == "F" {
            for _ in 0..<repeats {
                let startPosWorld = turtle.origin
                let radAngle = DEG2RAD*turtle.angle
                turtle.origin.x += ls.drawLength*cosf(radAngle)
                turtle.origin.y += ls.drawLength*sinf(radAngle)
                let startPosScreen = Vector2(x: startPosWorld.x + screenCenter.x, y: startPosWorld.y + screenCenter.y)
                let endPosScreen = Vector2(x: turtle.origin.x + screenCenter.x, y: turtle.origin.y + screenCenter.y)

                DrawLineEx(startPosScreen, endPosScreen, 2, Fade(.black, 0.2))
            }

            repeats = 1
        } else if step == "+" {
            for _ in 0..<repeats { turtle.angle += ls.theta }

            repeats = 1
        } else if step == "-" {
            for _ in 0..<repeats { turtle.angle += -ls.theta }

            repeats = 1
        } else if step == "[" { PushTurtleState(turtle) }
        else if step == "]" { turtle = PopTurtleState() }
        else if let digit = step.wholeNumberValue { repeats = digit }  // C checks for '0' to '9' by ASCII code
    }

    turtleStack.removeAll()
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shapes] example - penrose tile")

let drawLength: Float = 460.0
let minGenerations = 0
let maxGenerations = 4
var generations = 0

// Initializee new penrose tile
var ls = CreatePenroseLSystem(drawLength*(Float(generations)/Float(maxGenerations)))
for _ in 0..<generations { BuildProductionStep(&ls) }

SetTargetFPS(120)  // Set our game to run at 120 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    var rebuild = false
    if IsKeyPressed(.up) {
        if generations < maxGenerations {
            generations += 1
            rebuild = true
        }
    } else if IsKeyPressed(.down) {
        if generations > minGenerations {
            generations -= 1
            if generations > 0 { rebuild = true }
        }
    }

    if rebuild {
        ls = CreatePenroseLSystem(drawLength*(Float(generations)/Float(maxGenerations)))
        for _ in 0..<generations { BuildProductionStep(&ls) }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if generations > 0 { DrawPenroseLSystem(&ls) }

        DrawText("penrose l-system", 10, 10, 20, .darkGray)
        DrawText("press up or down to change generations", 10, 30, 20, .darkGray)
        DrawText("generations: \(generations)", 10, 50, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
