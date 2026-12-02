/*******************************************************************************************
*
*   raylib [shaders] example - spotlight rendering
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.7
*
*   Example contributed by Chris Camacho (@chriscamacho) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Chris Camacho (@chriscamacho) and Ramon Santamaria (@raysan5)
*
********************************************************************************************
*
*   The shader makes alpha holes in the forground to give the appearance of a top
*   down look at a spotlight casting a pool of light...
*
*   The right hand side of the screen there is just enough light to see whats
*   going on without the spot light, great for a stealth type game where you
*   have to avoid the spotlights
*
*   The left hand side of the screen is in pitch dark except for where the spotlights are
*
*   Although this example doesn't scale like the letterbox example, you could integrate
*   the two techniques, but by scaling the actual colour of the render texture rather
*   than using alpha as a mask
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_spotlight_rendering.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shaders are included.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/shaders folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shaders are copied.
let GLSL_VERSION = 330

let MAX_SPOTS = 3  // NOTE: It must be the same as define in shader
let MAX_STARS = 400

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Spot data
struct Spot {
    var position: Vector2 = Vector2()
    var speed: Vector2 = Vector2()
    var inner: Float = 0
    var radius: Float = 0

    // Shader locations
    // C stores these as unsigned ints; they're kept as the Int that GetShaderLocation() returns
    var positionLoc = 0
    var innerLoc = 0
    var radiusLoc = 0
}

// Stars in the star field have a position and velocity
struct Star {
    var position: Vector2 = Vector2()
    var speed: Vector2 = Vector2()
}

//--------------------------------------------------------------------------------------
// Module Functions Declaration
//--------------------------------------------------------------------------------------

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - spotlight rendering")
HideCursor()

let texRay: Texture = LoadTexture(resourcePath("raysan.png"))

var stars = [Star](repeating: Star(), count: MAX_STARS)

for n in 0..<MAX_STARS { ResetStar(&stars[n]) }

// Progress all the stars on, so they don't all start in the centre
for _ in 0..<screenWidth/2 {
    for n in 0..<MAX_STARS { UpdateStar(&stars[n]) }
}

var frameCounter = 0

// Use default vert shader
let shdrSpot: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/spotlight.fs"))

// Get the locations of spots in the shader
var spots = [Spot](repeating: Spot(), count: MAX_SPOTS)

for i in 0..<MAX_SPOTS {
    // C writes the digit into the 'x' of "spots[x].pos"; interpolation builds the same names
    let posName = "spots[\(i)].pos"
    let innerName = "spots[\(i)].inner"
    let radiusName = "spots[\(i)].radius"

    spots[i].positionLoc = GetShaderLocation(shdrSpot, posName)
    spots[i].innerLoc = GetShaderLocation(shdrSpot, innerName)
    spots[i].radiusLoc = GetShaderLocation(shdrSpot, radiusName)
}

// Tell the shader how wide the screen is so we can have
// a pitch black half and a dimly lit half
let wLoc = GetShaderLocation(shdrSpot, "screenWidth")
var sw: Float = Float(GetScreenWidth())
SetShaderValue(shdrSpot, wLoc, &sw, .float)

// Randomize the locations and velocities of the spotlights
// and initialize the shader locations
for i in 0..<MAX_SPOTS {
    spots[i].position.x = Float(GetRandomValue(64, screenWidth - 64))
    spots[i].position.y = Float(GetRandomValue(64, screenHeight - 64))
    spots[i].speed = Vector2(x: 0, y: 0)

    while (fabsf(spots[i].speed.x) + fabsf(spots[i].speed.y)) < 2 {
        // As in C, the range is -400 to 40, so most spots start with negative speeds on both axes
        spots[i].speed.x = Float(GetRandomValue(-400, 40))/25.0
        spots[i].speed.y = Float(GetRandomValue(-400, 40))/25.0
    }

    spots[i].inner = 28.0*Float(i + 1)
    spots[i].radius = 48.0*Float(i + 1)

    // C passes &spots[i].position.x for the vec2; the whole Vector2 is the same two floats
    SetShaderValue(shdrSpot, spots[i].positionLoc, &spots[i].position, .vec2)
    SetShaderValue(shdrSpot, spots[i].innerLoc, &spots[i].inner, .float)
    SetShaderValue(shdrSpot, spots[i].radiusLoc, &spots[i].radius, .float)
}

SetTargetFPS(60)  // Set  to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    frameCounter += 1

    // Move the stars, resetting them if the go offscreen
    for n in 0..<MAX_STARS { UpdateStar(&stars[n]) }

    // Update the spots, send them to the shader
    for i in 0..<MAX_SPOTS {
        if i == 0 {
            let mp: Vector2 = GetMousePosition()
            spots[i].position.x = mp.x
            spots[i].position.y = Float(screenHeight) - mp.y
        } else {
            spots[i].position.x += spots[i].speed.x
            spots[i].position.y += spots[i].speed.y

            if spots[i].position.x < 64 { spots[i].speed.x = -spots[i].speed.x }
            if spots[i].position.x > Float(screenWidth - 64) { spots[i].speed.x = -spots[i].speed.x }
            if spots[i].position.y < 64 { spots[i].speed.y = -spots[i].speed.y }
            if spots[i].position.y > Float(screenHeight - 64) { spots[i].speed.y = -spots[i].speed.y }
        }

        SetShaderValue(shdrSpot, spots[i].positionLoc, &spots[i].position, .vec2)
    }

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.darkBlue)

        // Draw stars and bobs
        for n in 0..<MAX_STARS {
            // Single pixel is just too small these days!
            DrawRectangle(Int(stars[n].position.x), Int(stars[n].position.y), 2, 2, .white)
        }

        for i in 0..<16 {
            let x: Float = Float(screenWidth)/2.0 + cosf(Float(frameCounter + i*8)/51.45)*(Float(screenWidth)/2.2) - 32
            let y: Float = Float(screenHeight)/2.0 + sinf(Float(frameCounter + i*8)/17.87)*(Float(screenHeight)/4.2)
            DrawTexture(texRay, Int(x), Int(y), .white)
        }

        // Draw spot lights
        BeginShaderMode(shdrSpot)
            // Instead of a blank rectangle you could render here
            // a render texture of the full screen used to do screen
            // scaling (slight adjustment to shader would be required
            // to actually pay attention to the colour!)
            DrawRectangle(0, 0, screenWidth, screenHeight, .white)
        EndShaderMode()

        DrawFPS(10, 10)

        DrawText("Move the mouse!", 10, 30, 20, .green)
        DrawText("Pitch Black", Int(Float(screenWidth)*0.2), screenHeight/2, 20, .green)
        DrawText("Dark", Int(Float(screenWidth)*0.66), screenHeight/2, 20, .green)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texRay)
UnloadShader(shdrSpot)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//--------------------------------------------------------------------------------------
// Module Functions Definition
//--------------------------------------------------------------------------------------
func ResetStar(_ star: inout Star) {
    star.position = Vector2(x: Float(GetScreenWidth())/2.0, y: Float(GetScreenHeight())/2.0)

    star.speed.x = Float(GetRandomValue(-1000, 1000))/100.0
    star.speed.y = Float(GetRandomValue(-1000, 1000))/100.0

    // C writes !(fabsf(x) + (fabsf(y) > 1)), adding the comparison as 0 or 1, so this only
    // repeats while x is 0 and y is within 1. The Swift spells out that same test
    while fabsf(star.speed.x) == 0 && !(fabsf(star.speed.y) > 1) {
        star.speed.x = Float(GetRandomValue(-1000, 1000))/100.0
        star.speed.y = Float(GetRandomValue(-1000, 1000))/100.0
    }

    star.position = Vector2Add(star.position, Vector2Multiply(star.speed, Vector2(x: 8.0, y: 8.0)))
}

func UpdateStar(_ star: inout Star) {
    star.position = Vector2Add(star.position, star.speed)

    if (star.position.x < 0) || (star.position.x > Float(GetScreenWidth())) || (star.position.y < 0) || (star.position.y > Float(GetScreenHeight())) { ResetStar(&star) }
}
