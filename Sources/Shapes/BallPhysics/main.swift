/*******************************************************************************************
*
*   raylib [shapes] example - ball physics
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by David Buzatto (@davidbuzatto) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 David Buzatto (@davidbuzatto)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_ball_physics.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_BALLS = 5000  // Maximum quantity of balls

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Ball data type
struct Ball {
    var position = Vector2()
    var speed = Vector2()
    var prevPosition = Vector2()
    var radius: Float = 0
    var friction: Float = 0
    var elasticity: Float = 0
    var color = Color.blank
    var grabbed = false
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - ball physics")

// C allocates room for MAX_BALLS with RL_MALLOC and frees it with RL_FREE. A Swift array
// grows as balls are added and frees itself, so ballCount is the array's count.
var balls: [Ball] = []

// Init first ball in the array
balls.append(Ball(
    position: Vector2(x: Float(GetScreenWidth())/2.0, y: Float(GetScreenHeight())/2.0),
    speed: Vector2(x: 200, y: 200),
    prevPosition: Vector2(),
    radius: 40,
    friction: 0.99,
    elasticity: 0.9,
    color: .blue,
    grabbed: false
))

var grabbedBall: Int?          // The index of the ball that is grabbed; C keeps a pointer
var pressOffset = Vector2()    // Mouse press offset relative to the ball that grabbedd

var gravity: Float = 100       // World gravity

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let delta = GetFrameTime()
    let mousePos = GetMousePosition()

    // Checks if a ball was grabbed
    if IsMouseButtonPressed(.left) {
        for i in balls.indices.reversed() {
            pressOffset.x = mousePos.x - balls[i].position.x
            pressOffset.y = mousePos.y - balls[i].position.y

            // If the distance between the ball position and the mouse press position
            // is less than or equal to the ball radius, the event occurred inside the ball
            if hypotf(pressOffset.x, pressOffset.y) <= balls[i].radius {
                balls[i].grabbed = true
                grabbedBall = i
                break
            }
        }
    }

    // Releases any ball the was grabbed
    if IsMouseButtonReleased(.left) {
        if let i = grabbedBall {
            balls[i].grabbed = false
            grabbedBall = nil
        }
    }

    // Creates a new ball
    if IsMouseButtonPressed(.right) || (IsKeyDown(.leftControl) && IsMouseButtonDown(.right)) {
        if balls.count < MAX_BALLS {
            balls.append(Ball(
                position: mousePos,
                speed: Vector2(x: Float(GetRandomValue(-300, 300)), y: Float(GetRandomValue(-300, 300))),
                prevPosition: Vector2(),
                radius: 20.0 + Float(GetRandomValue(0, 30)),
                friction: 0.99,
                elasticity: 0.9,
                color: Color(r: UInt8(GetRandomValue(0, 255)), g: UInt8(GetRandomValue(0, 255)), b: UInt8(GetRandomValue(0, 255)), a: 255),
                grabbed: false
            ))
        }
    }

    // Shake balls
    if IsMouseButtonPressed(.middle) {
        for i in balls.indices where !balls[i].grabbed {
            balls[i].speed = Vector2(x: Float(GetRandomValue(-2000, 2000)), y: Float(GetRandomValue(-2000, 2000)))
        }
    }

    // Changes gravity
    gravity += GetMouseWheelMove()*5

    // Updates each ball state
    // C changes each ball through a pointer. Swift copies it out, changes the copy, and
    // writes it back at the end.
    for i in balls.indices {
        var ball = balls[i]

        // The ball is not grabbed
        if !ball.grabbed {
            // Ball repositioning using the velocity
            ball.position.x += ball.speed.x * delta
            ball.position.y += ball.speed.y * delta

            // Does the ball hit the screen right boundary?
            if (ball.position.x + ball.radius) >= Float(screenWidth) {
                ball.position.x = Float(screenWidth) - ball.radius  // Ball repositioning
                ball.speed.x = -ball.speed.x*ball.elasticity  // Elasticity makes the ball lose 10% of its velocity on hit
            }
            // Does the ball hit the screen left boundary?
            else if (ball.position.x - ball.radius) <= 0 {
                ball.position.x = ball.radius
                ball.speed.x = -ball.speed.x*ball.elasticity
            }

            // The same for y axis
            if (ball.position.y + ball.radius) >= Float(screenHeight) {
                ball.position.y = Float(screenHeight) - ball.radius
                ball.speed.y = -ball.speed.y*ball.elasticity
            } else if (ball.position.y - ball.radius) <= 0 {
                ball.position.y = ball.radius
                ball.speed.y = -ball.speed.y*ball.elasticity
            }

            // Friction makes the ball lose 1% of its velocity each frame
            ball.speed.x = ball.speed.x*ball.friction
            // Gravity affects only the y axis
            ball.speed.y = ball.speed.y*ball.friction + gravity
        } else {
            // Ball repositioning using the mouse position
            ball.position.x = mousePos.x - pressOffset.x
            ball.position.y = mousePos.y - pressOffset.y

            // While the ball is grabbed, recalculates its velocity
            ball.speed.x = (ball.position.x - ball.prevPosition.x)/delta
            ball.speed.y = (ball.position.y - ball.prevPosition.y)/delta
            ball.prevPosition = ball.position
        }

        balls[i] = ball
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        for ball in balls {
            DrawCircleV(ball.position, ball.radius, ball.color)
            DrawCircleLinesV(ball.position, ball.radius, .black)
        }

        DrawText("grab a ball by pressing with the mouse and throw it by releasing", 10, 10, 10, .darkGray)
        DrawText("right click to create new balls (keep left control pressed to create a lot)", 10, 30, 10, .darkGray)
        DrawText("use mouse wheel to change gravity", 10, 50, 10, .darkGray)
        DrawText("middle click to shake", 10, 70, 10, .darkGray)
        DrawText("BALL COUNT: \(balls.count)", 10, Int(GetScreenHeight()) - 70, 20, .black)
        DrawText(TextFormat("GRAVITY: %.2f", gravity), 10, Int(GetScreenHeight()) - 40, 20, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
