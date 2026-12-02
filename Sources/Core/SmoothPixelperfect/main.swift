/*******************************************************************************************
*
*   raylib [core] example - smooth pixelperfect
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 3.7, last time updated with raylib 4.0
*
*   Example contributed by Giancamillo Alessandroni (@NotManyIdeasDev) and
*   reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Giancamillo Alessandroni (@NotManyIdeasDev) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_smooth_pixelperfect.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

let virtualScreenWidth = 160
let virtualScreenHeight = 90

let virtualRatio: Float = Float(screenWidth)/Float(virtualScreenWidth)

InitWindow(screenWidth, screenHeight, "raylib [core] example - smooth pixelperfect")

var worldSpaceCamera = Camera2D()  // Game world camera
worldSpaceCamera.zoom = 1.0

var screenSpaceCamera = Camera2D()  // Smoothing camera
screenSpaceCamera.zoom = 1.0

// Load render texture to draw all our objects
let target = LoadRenderTexture(virtualScreenWidth, virtualScreenHeight)

var rec01 = Rectangle(x: 70.0, y: 35.0, width: 20.0, height: 20.0)
var rec02 = Rectangle(x: 90.0, y: 55.0, width: 30.0, height: 10.0)
var rec03 = Rectangle(x: 80.0, y: 65.0, width: 15.0, height: 25.0)

// The target's height is flipped (in the source Rectangle), due to OpenGL reasons
var sourceRec = Rectangle(x: 0.0, y: 0.0, width: Float(target.texture.width), height: -Float(target.texture.height))
var destRec = Rectangle(x: -virtualRatio, y: -virtualRatio, width: Float(screenWidth) + (virtualRatio*2), height: Float(screenHeight) + (virtualRatio*2))

var origin = Vector2(x: 0.0, y: 0.0)

var rotation: Float = 0.0

var cameraX: Float = 0.0
var cameraY: Float = 0.0

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    rotation += 60.0*GetFrameTime()  // Rotate the rectangles, 60 degrees per second

    // Make the camera move to demonstrate the effect
    cameraX = (sinf(Float(GetTime()))*50.0) - 10.0
    cameraY = cosf(Float(GetTime()))*30.0

    // Set the camera's target to the values computed above
    screenSpaceCamera.target = Vector2(x: cameraX, y: cameraY)

    // Round worldSpace coordinates, keep decimals into screenSpace coordinates
    worldSpaceCamera.target.x = truncf(screenSpaceCamera.target.x)
    screenSpaceCamera.target.x -= worldSpaceCamera.target.x
    screenSpaceCamera.target.x *= virtualRatio

    worldSpaceCamera.target.y = truncf(screenSpaceCamera.target.y)
    screenSpaceCamera.target.y -= worldSpaceCamera.target.y
    screenSpaceCamera.target.y *= virtualRatio
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginTextureMode(target)
        ClearBackground(.rayWhite)

        BeginMode2D(worldSpaceCamera)
            DrawRectanglePro(rec01, origin, rotation, .black)
            DrawRectanglePro(rec02, origin, -rotation, .red)
            DrawRectanglePro(rec03, origin, rotation + 45.0, .blue)
        EndMode2D()
    EndTextureMode()

    BeginDrawing()
        ClearBackground(.red)

        BeginMode2D(screenSpaceCamera)
            DrawTexturePro(target.texture, sourceRec, destRec, origin, 0.0, .white)
        EndMode2D()

        DrawText("Screen resolution: \(screenWidth)x\(screenHeight)", 10, 10, 20, .darkBlue)
        DrawText("World resolution: \(virtualScreenWidth)x\(virtualScreenHeight)", 10, 40, 20, .darkGreen)
        DrawFPS(GetScreenWidth() - 95, 10)
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(target)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
