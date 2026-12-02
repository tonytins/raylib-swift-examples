/*******************************************************************************************
*
*   raylib [textures] example - particles blending
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 1.7, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_particles_blending.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/textures folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

let MAX_PARTICLES = 200

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Particle structure
struct Particle {
    var position: Vector2 = Vector2()
    var color: Color = Color()
    var alpha: Float = 0
    var size: Float = 0
    var rotation: Float = 0
    var active: Bool = false  // NOTE: Use it to activate/deactive particle
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - particles blending")

// Particles pool, reuse them!
var mouseTail = Array(repeating: Particle(), count: MAX_PARTICLES)

// Initialize particles
for i in 0..<MAX_PARTICLES {
    mouseTail[i].position = Vector2(x: 0, y: 0)
    mouseTail[i].color = Color(r: UInt8(GetRandomValue(0, 255)), g: UInt8(GetRandomValue(0, 255)), b: UInt8(GetRandomValue(0, 255)), a: 255)
    mouseTail[i].alpha = 1.0
    mouseTail[i].size = Float(GetRandomValue(1, 30))/20.0
    mouseTail[i].rotation = Float(GetRandomValue(0, 360))
    mouseTail[i].active = false
}

var gravity: Float = 3.0

var smoke: Texture2D = LoadTexture(resourcePath("spark_flame.png"))

var blending: BlendMode = .alpha

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------

    // Activate one particle every frame and Update active particles
    // NOTE: Particles initial position should be mouse position when activated
    // NOTE: Particles fall down with gravity and rotation... and disappear after 2 seconds (alpha = 0)
    // NOTE: When a particle disappears, active = false and it can be reused
    for i in 0..<MAX_PARTICLES {
        if !mouseTail[i].active {
            mouseTail[i].active = true
            mouseTail[i].alpha = 1.0
            mouseTail[i].position = GetMousePosition()
            break  // C sets i = MAX_PARTICLES to end the loop
        }
    }

    for i in 0..<MAX_PARTICLES {
        if mouseTail[i].active {
            mouseTail[i].position.y += gravity/2
            mouseTail[i].alpha -= 0.005

            if mouseTail[i].alpha <= 0.0 { mouseTail[i].active = false }

            mouseTail[i].rotation += 2.0
        }
    }

    if IsKeyPressed(.space) {
        if blending == .alpha { blending = .additive }
        else { blending = .alpha }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.darkGray)

        BeginBlendMode(blending)

            // Draw active particles
            for i in 0..<MAX_PARTICLES {
                if mouseTail[i].active { DrawTexturePro(smoke, Rectangle(x: 0.0, y: 0.0, width: Float(smoke.width), height: Float(smoke.height)), Rectangle(x: mouseTail[i].position.x, y: mouseTail[i].position.y, width: Float(smoke.width)*mouseTail[i].size, height: Float(smoke.height)*mouseTail[i].size), Vector2(x: Float(smoke.width)*mouseTail[i].size/2.0, y: Float(smoke.height)*mouseTail[i].size/2.0), mouseTail[i].rotation, Fade(mouseTail[i].color, mouseTail[i].alpha)) }
            }

        EndBlendMode()

        DrawText("PRESS SPACE to CHANGE BLENDING MODE", 180, 20, 20, .black)

        if blending == .alpha { DrawText("ALPHA BLENDING", 290, screenHeight - 40, 20, .black) }
        else { DrawText("ADDITIVE BLENDING", 280, screenHeight - 40, 20, .rayWhite) }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(smoke)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
