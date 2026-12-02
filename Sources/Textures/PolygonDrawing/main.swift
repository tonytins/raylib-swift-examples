/*******************************************************************************************
*
*   raylib [textures] example - polygon drawing
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 3.7, last time updated with raylib 3.7
*
*   Example contributed by Chris Camacho (@chriscamacho) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Chris Camacho (@chriscamacho) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_polygon_drawing.c.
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

let MAX_POINTS = 11  // 10 points and back to the start

// Draw textured polygon, defined by vertex and texture coordinates

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - polygon drawing")

// Define texture coordinates to map our texture to poly
let texcoords: [Vector2] = [Vector2(x: 0.75, y: 0.0), Vector2(x: 0.25, y: 0.0), Vector2(x: 0.0, y: 0.5), Vector2(x: 0.0, y: 0.75), Vector2(x: 0.25, y: 1.0), Vector2(x: 0.375, y: 0.875), Vector2(x: 0.625, y: 0.875), Vector2(x: 0.75, y: 1.0), Vector2(x: 1.0, y: 0.75), Vector2(x: 1.0, y: 0.5), Vector2(x: 0.75, y: 0.0)]  // Close the poly

// Define the base poly vertices from the UV's
// NOTE: They can be specified in any other way
var points = Array(repeating: Vector2(), count: MAX_POINTS)
for i in 0..<MAX_POINTS {
    points[i].x = (texcoords[i].x - 0.5)*256.0
    points[i].y = (texcoords[i].y - 0.5)*256.0
}

// Define the vertices drawing position
// NOTE: Initially same as points but updated every frame
var positions = Array(repeating: Vector2(), count: MAX_POINTS)
for i in 0..<MAX_POINTS { positions[i] = points[i] }

// Load texture to be mapped to poly
var texture: Texture = LoadTexture(resourcePath("cat.png"))

var angle: Float = 0.0  // Rotation angle (in degrees)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Update points rotation with an angle transform
    // NOTE: Base points position are not modified
    angle += 1
    for i in 0..<MAX_POINTS { positions[i] = Vector2Rotate(points[i], angle*DEG2RAD) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("textured polygon", 20, 20, 20, .darkGray)

        DrawTexturePoly(texture, Vector2(x: Float(GetScreenWidth())/2.0, y: Float(GetScreenHeight())/2.0), positions, texcoords, MAX_POINTS, .white)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

// Draw textured polygon, defined by vertex and texture coordinates
// NOTE: Polygon center must have straight line path to all points
// without crossing perimeter, points must be in anticlockwise order
// C takes pointers to the two arrays; Swift takes the arrays, keeping C's pointCount
func DrawTexturePoly(_ texture: Texture2D, _ center: Vector2, _ points: [Vector2], _ texcoords: [Vector2], _ pointCount: Int, _ tint: Color) {
    rlSetTexture(texture.id)
    rlBegin(RL_TRIANGLES)

        rlColor4ub(tint.r, tint.g, tint.b, tint.a)

        for i in 0..<pointCount - 1 {
            rlTexCoord2f(0.5, 0.5)
            rlVertex2f(center.x, center.y)

            rlTexCoord2f(texcoords[i].x, texcoords[i].y)
            rlVertex2f(points[i].x + center.x, points[i].y + center.y)

            rlTexCoord2f(texcoords[i + 1].x, texcoords[i + 1].y)
            rlVertex2f(points[i + 1].x + center.x, points[i + 1].y + center.y)
        }
    rlEnd()

    rlSetTexture(0)
}
