/*******************************************************************************************
*
*   raylib [shapes] example - double pendulum
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by JoeCheong (@Joecheong2006) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 JoeCheong (@Joecheong2006)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_double_pendulum.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Constant for Simulation
let SIMULATION_STEPS = 30
let G: Float = 9.81

//----------------------------------------------------------------------------------
// Module Functions Declaration
//----------------------------------------------------------------------------------

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.windowHighdpi)
InitWindow(screenWidth, screenHeight, "raylib [shapes] example - double pendulum")

// Simulation Parameters
var l1: Float = 15.0
var m1: Float = 0.2
var theta1: Float = DEG2RAD*170
var w1: Float = 0
var l2: Float = 15.0
var m2: Float = 0.1
var theta2: Float = DEG2RAD*0
var w2: Float = 0
var lengthScaler: Float = 0.1
var totalM: Float = m1 + m2

var previousPosition: Vector2 = CalculateDoublePendulumEndPoint(l1, theta1, l2, theta2)
previousPosition.x += (Float(screenWidth)/2)
previousPosition.y += (Float(screenHeight)/2 - 100)

// Scale length
var L1: Float = l1*lengthScaler
var L2: Float = l2*lengthScaler

// Draw parameters
var lineThick: Float = 20
var trailThick: Float = 2
var fateAlpha: Float = 0.01

// Create framebuffer
let target = LoadRenderTexture(screenWidth, screenHeight)
SetTextureFilter(target.texture, .bilinear)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let dt: Float = GetFrameTime()
    let step: Float = dt/Float(SIMULATION_STEPS)
    let step2: Float = step*step

    // Update Physics - larger steps = better approximation
    for _ in 0..<SIMULATION_STEPS {
        let delta: Float = theta1 - theta2
        let sinD: Float = sinf(delta)
        let cosD: Float = cosf(delta)
        let cos2D: Float = cosf(2*delta)
        let ww1: Float = w1*w1
        let ww2: Float = w2*w2

        // Calculate a1
        let a1: Float = (-G*(2*m1 + m2)*sinf(theta1) - m2*G*sinf(theta1 - 2*theta2) - 2*sinD*m2*(ww2*L2 + ww1*L1*cosD)) /
                    (L1*(2*m1 + m2 - m2*cos2D))

        // Calculate a2
        let a2: Float = (2*sinD*(ww1*L1*totalM + G*totalM*cosf(theta1) + ww2*L2*m2*cosD)) /
                    (L2*(2*m1 + m2 - m2*cos2D))

        // Update thetas
        theta1 += w1*step + 0.5*a1*step2
        theta2 += w2*step + 0.5*a2*step2

        // Update omegas
        w1 += a1*step
        w2 += a2*step
    }

    // Calculate position
    var currentPosition: Vector2 = CalculateDoublePendulumEndPoint(l1, theta1, l2, theta2)
    currentPosition.x += Float(screenWidth)/2
    currentPosition.y += Float(screenHeight)/2 - 100

    // Draw to render texture
    BeginTextureMode(target)
        // Draw a transparent rectangle - smaller alpha = longer trails
        DrawRectangle(0, 0, screenWidth, screenHeight, Fade(.black, fateAlpha))

        // Draw trail
        DrawCircleV(previousPosition, trailThick, .red)
        DrawLineEx(previousPosition, currentPosition, trailThick*2, .red)
    EndTextureMode()

    // Update previous position
    previousPosition = currentPosition
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.black)

        // Draw trails texture
        DrawTextureRec(target.texture, Rectangle(x: 0, y: 0, width: Float(target.texture.width), height: Float(-target.texture.height)), Vector2(x: 0, y: 0), .white)

        // Draw double pendulum
        DrawRectanglePro(Rectangle(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0 - 100, width: 10*l1, height: lineThick), Vector2(x: 0, y: lineThick*0.5), 90 - RAD2DEG*theta1, .rayWhite)

        let endpoint1: Vector2 = CalculatePendulumEndPoint(l1, theta1)
        DrawRectanglePro(Rectangle(x: Float(screenWidth)/2.0 + endpoint1.x, y: Float(screenHeight)/2.0 - 100 + endpoint1.y, width: 10*l2, height: lineThick), Vector2(x: 0, y: lineThick*0.5), 90 - RAD2DEG*theta2, .rayWhite)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(target)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Calculate pendulum end point
func CalculatePendulumEndPoint(_ l: Float, _ theta: Float) -> Vector2 {
    return Vector2(x: 10*l*sinf(theta), y: 10*l*cosf(theta))
}

// Calculate double pendulum end point
func CalculateDoublePendulumEndPoint(_ l1: Float, _ theta1: Float, _ l2: Float, _ theta2: Float) -> Vector2 {
    let endpoint1: Vector2 = CalculatePendulumEndPoint(l1, theta1)
    let endpoint2: Vector2 = CalculatePendulumEndPoint(l2, theta2)
    return Vector2(x: endpoint1.x + endpoint2.x, y: endpoint1.y + endpoint2.y)
}
