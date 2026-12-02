/*******************************************************************************************
*
*   raylib [textures] example - bunnymark
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 1.6, last time updated with raylib 2.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2014-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_bunnymark.c.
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

let MAX_BUNNIES = 80000  // 80K bunnies limit

// This is the maximum amount of elements (quads) per batch
// NOTE: This value is defined in [rlgl] module and can be changed there
let MAX_BATCH_ELEMENTS = 8192

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
struct Bunny {
    var position: Vector2 = Vector2()
    var speed: Vector2 = Vector2()
    var color: Color = Color()
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - bunnymark")

// Load bunny texture
var texBunny: Texture2D = LoadTexture(resourcePath("raybunny.png"))

// C allocates room for MAX_BUNNIES up front and keeps a separate count; the array reserves
// the same room, and its count is the bunnies counter
var bunnies: [Bunny] = []  // Bunnies array
bunnies.reserveCapacity(MAX_BUNNIES)

var paused = false

//SetTargetFPS(60);               // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsMouseButtonDown(.left) {
        // Create more bunnies
        for _ in 0..<100 {
            if bunnies.count < MAX_BUNNIES {
                bunnies.append(Bunny(
                    position: GetMousePosition(),
                    speed: Vector2(x: Float(GetRandomValue(-250, 250)), y: Float(GetRandomValue(-250, 250))),
                    color: Color(r: UInt8(GetRandomValue(50, 240)), g: UInt8(GetRandomValue(80, 240)), b: UInt8(GetRandomValue(100, 240)), a: 255)
                ))
            }
        }
    }

    if IsKeyPressed(.p) { paused = !paused }

    if !paused {
        // Update bunnies
        for i in bunnies.indices {
            bunnies[i].position.x += bunnies[i].speed.x*GetFrameTime()
            bunnies[i].position.y += bunnies[i].speed.y*GetFrameTime()

            if ((bunnies[i].position.x + Float(texBunny.width)/2) > Float(GetScreenWidth())) || ((bunnies[i].position.x + Float(texBunny.width)/2) < 0) { bunnies[i].speed.x *= -1 }
            if ((bunnies[i].position.y + Float(texBunny.height)/2) > Float(GetScreenHeight())) || ((bunnies[i].position.y + Float(texBunny.height)/2 - 40) < 0) { bunnies[i].speed.y *= -1 }
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        for i in bunnies.indices {
            // NOTE: When internal batch buffer limit is reached (MAX_BATCH_ELEMENTS),
            // a draw call is launched and buffer starts being filled again;
            // before issuing a draw call, updated vertex data from internal CPU buffer is send to GPU...
            // Process of sending data is costly and it could happen that GPU data has not been completely
            // processed for drawing while new data is tried to be sent (updating current in-use buffers)
            // it could generates a stall and consequently a frame drop, limiting the number of drawn bunnies
            DrawTexture(texBunny, Int(bunnies[i].position.x), Int(bunnies[i].position.y), bunnies[i].color)
        }

        DrawRectangle(0, 0, screenWidth, 40, .black)
        DrawText("bunnies: \(bunnies.count)", 120, 10, 20, .green)
        DrawText("batched draw calls: \(1 + bunnies.count/MAX_BATCH_ELEMENTS)", 320, 10, 20, .maroon)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------

UnloadTexture(texBunny)  // Unload bunny texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
