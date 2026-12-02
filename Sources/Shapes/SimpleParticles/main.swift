/*******************************************************************************************
*
*   raylib [shapes] example - simple particles
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.6, last time updated with raylib 5.6
*
*   Example contributed by Jordi Santonja (@JordSant)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Jordi Santonja (@JordSant)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_simple_particles.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

// Foundation for cos() and sin(); C gets cosf() and sinf() from math.h.
import Foundation
import Raylib

let MAX_PARTICLES = 3000  // Max number of particles

// raylib's DEG2RAD is a macro built from another macro (PI/180.0f). Swift only imports
// macros that are plain values, so it's defined here from PI, which does come through.
let DEG2RAD = PI/180.0

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Int raw values let the arrow keys step through the types, as C's ++ and -- do.
enum ParticleType: Int {
    case water = 0
    case smoke
    case fire
}

let particleTypeNames = ["WATER", "SMOKE", "FIRE"]

struct Particle {
    var type = ParticleType.water   // Particle type (WATER, SMOKE, FIRE)
    var position = Vector2()        // Particle position on screen
    var velocity = Vector2()        // Particle current speed and direction
    var radius: Float = 0           // Particle radius
    var color = Color()             // Particle color
    var lifeTime: Float = 0         // Particle life time
    var alive = false               // Particle alive: inside screen and life time
}

// C allocates the buffer with RL_CALLOC and frees it with RL_FREE. A Swift array owns its
// storage, so there's nothing to free.
struct CircularBuffer {
    var head = 0                    // Index for the next write
    var tail = 0                    // Index for the next read
    var buffer = Array(repeating: Particle(), count: MAX_PARTICLES)  // Particle buffer array
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - simple particles")

// Definition of particles
var circularBuffer = CircularBuffer()

// Particle emitter parameters
var emissionRate = -2          // Negative: on average every -X frames. Positive: particles per frame
var currentType = ParticleType.water
var emitterPosition = Vector2(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0)

SetTargetFPS(60)               // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {   // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Emit new particles: when emissionRate is 1, emit every frame
    if emissionRate < 0 {
        // C's rand()%n; Swift's random(in:) picks from the range directly.
        if Int.random(in: 0..<(-emissionRate)) == 0 { EmitParticle(&circularBuffer, emitterPosition, currentType) }
    } else {
        for _ in 0...emissionRate { EmitParticle(&circularBuffer, emitterPosition, currentType) }
    }

    // Update the parameters of each particle
    UpdateParticles(&circularBuffer, screenWidth, screenHeight)

    // Remove dead particles from the circular buffer
    UpdateCircularBuffer(&circularBuffer)

    // Change Particle Emission Rate (UP/DOWN arrows)
    if IsKeyPressed(.up) { emissionRate += 1 }
    if IsKeyPressed(.down) { emissionRate -= 1 }

    // Change Particle Type (LEFT/RIGHT arrows)
    if IsKeyPressed(.right) { currentType = currentType == .fire ? .water : ParticleType(rawValue: currentType.rawValue + 1)! }
    if IsKeyPressed(.left) { currentType = currentType == .water ? .fire : ParticleType(rawValue: currentType.rawValue - 1)! }

    if IsMouseButtonDown(.left) { emitterPosition = GetMousePosition() }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Call the function with a loop to draw all particles
        DrawParticles(circularBuffer)

        // Draw UI and Instructions
        DrawRectangle(5, 5, 315, 75, Fade(.skyBlue, 0.5))
        DrawRectangleLines(5, 5, 315, 75, .blue)

        DrawText("CONTROLS:", 15, 15, 10, .black)
        DrawText("UP/DOWN: Change Particle Emission Rate", 15, 35, 10, .black)
        DrawText("LEFT/RIGHT: Change Particle Type (Water, Smoke, Fire)", 15, 55, 10, .black)

        if emissionRate < 0 { DrawText("Particles every \(-emissionRate) frames | Type: \(particleTypeNames[currentType.rawValue])", 15, 95, 10, .darkGray) }
        else { DrawText("\(emissionRate + 1) Particles per frame | Type: \(particleTypeNames[currentType.rawValue])", 15, 95, 10, .darkGray) }

        DrawFPS(screenWidth - 80, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()          // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// C passes the buffer by pointer; Swift passes it inout, with & at the call site.
func EmitParticle(_ circularBuffer: inout CircularBuffer, _ emitterPosition: Vector2, _ type: ParticleType) {
    // If buffer is full, there's no index for the new particle
    if let index = AddToCircularBuffer(&circularBuffer) {
        var newParticle = Particle()

        // Fill particle properties
        newParticle.position = emitterPosition
        newParticle.alive = true
        newParticle.lifeTime = 0.0
        newParticle.type = type
        var speed = Float(Int.random(in: 0..<10))/5.0
        switch type {
        case .water:
            newParticle.radius = 5.0
            newParticle.color = .blue
        case .smoke:
            newParticle.radius = 7.0
            newParticle.color = .gray
        case .fire:
            newParticle.radius = 10.0
            newParticle.color = .yellow
            speed /= 10.0
        }

        let direction = Float(Int.random(in: 0..<360))
        newParticle.velocity = Vector2(x: speed*cos(direction*DEG2RAD), y: speed*sin(direction*DEG2RAD))

        circularBuffer.buffer[index] = newParticle
    }
}

// C returns a pointer into the buffer, or NULL when it's full. Swift returns the index,
// or nil, and the caller writes the particle through it.
func AddToCircularBuffer(_ circularBuffer: inout CircularBuffer) -> Int? {
    var index: Int? = nil

    // Check if buffer full
    if ((circularBuffer.head + 1)%MAX_PARTICLES) != circularBuffer.tail {
        // Add new particle to the head position and advance head
        index = circularBuffer.head
        circularBuffer.head = (circularBuffer.head + 1)%MAX_PARTICLES
    }

    return index
}

func UpdateParticles(_ circularBuffer: inout CircularBuffer, _ screenWidth: Int, _ screenHeight: Int) {
    var i = circularBuffer.tail
    while i != circularBuffer.head {
        // Update particle life and positions
        circularBuffer.buffer[i].lifeTime += 1.0/60.0 // 60 FPS -> 1/60 seconds per frame

        switch circularBuffer.buffer[i].type {
        case .water:
            circularBuffer.buffer[i].position.x += circularBuffer.buffer[i].velocity.x
            circularBuffer.buffer[i].velocity.y += 0.2   // Gravity
            circularBuffer.buffer[i].position.y += circularBuffer.buffer[i].velocity.y
        case .smoke:
            circularBuffer.buffer[i].position.x += circularBuffer.buffer[i].velocity.x
            circularBuffer.buffer[i].velocity.y -= 0.05  // Upwards
            circularBuffer.buffer[i].position.y += circularBuffer.buffer[i].velocity.y
            circularBuffer.buffer[i].radius += 0.5       // Increment radius: smoke expands
            // Dead particles stay in the loop until the tail passes them, so alpha goes
            // below zero. C's unsigned char wraps; Swift's UInt8 traps unless the
            // subtraction wraps explicitly with &-=.
            circularBuffer.buffer[i].color.a &-= 4       // Decrement alpha: smoke fades
            // If alpha transparent, particle dies
            if circularBuffer.buffer[i].color.a < 4 { circularBuffer.buffer[i].alive = false }
        case .fire:
            // Add a little horizontal oscillation to fire particles
            circularBuffer.buffer[i].position.x += circularBuffer.buffer[i].velocity.x + cos(circularBuffer.buffer[i].lifeTime*215.0)
            circularBuffer.buffer[i].velocity.y -= 0.05  // Upwards
            circularBuffer.buffer[i].position.y += circularBuffer.buffer[i].velocity.y
            circularBuffer.buffer[i].radius -= 0.15      // Decrement radius: fire shrinks
            circularBuffer.buffer[i].color.g &-= 3       // Decrement green: fire turns reddish starting from yellow
            // If radius too small, particle dies
            if circularBuffer.buffer[i].radius <= 0.02 { circularBuffer.buffer[i].alive = false }
        }

        // Disable particle when out of screen
        let center = circularBuffer.buffer[i].position
        let radius = circularBuffer.buffer[i].radius

        if (center.x < -radius) || (center.x > (Float(screenWidth) + radius)) ||
            (center.y < -radius) || (center.y > (Float(screenHeight) + radius)) {
            circularBuffer.buffer[i].alive = false
        }

        i = (i + 1)%MAX_PARTICLES
    }
}

func UpdateCircularBuffer(_ circularBuffer: inout CircularBuffer) {
    // Update circular buffer: advance tail over dead particles
    while (circularBuffer.tail != circularBuffer.head) && !circularBuffer.buffer[circularBuffer.tail].alive {
        circularBuffer.tail = (circularBuffer.tail + 1)%MAX_PARTICLES
    }
}

// Drawing only reads the buffer, so it's passed by value; Swift doesn't copy the array.
func DrawParticles(_ circularBuffer: CircularBuffer) {
    var i = circularBuffer.tail
    while i != circularBuffer.head {
        if circularBuffer.buffer[i].alive {
            DrawCircleV(circularBuffer.buffer[i].position,
                        circularBuffer.buffer[i].radius,
                        circularBuffer.buffer[i].color)
        }
        i = (i + 1)%MAX_PARTICLES
    }
}
