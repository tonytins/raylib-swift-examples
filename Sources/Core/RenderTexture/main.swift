/*******************************************************************************************
*
*   raylib [core] example - render texture
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_render_texture.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Initialization
//---------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - render texture")

// Define a render texture to render
var renderTextureWidth = 300
var renderTextureHeight = 300
var target: RenderTexture2D = LoadRenderTexture(renderTextureWidth, renderTextureHeight)

var ballPosition = Vector2(x: Float(renderTextureWidth)/2.0, y: Float(renderTextureHeight)/2.0)
var ballSpeed = Vector2(x: 5.0, y: 4.0)
// An int in C; a Float here, since it's only ever compared with and drawn as one.
let ballRadius: Float = 20

var rotation: Float = 0.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//----------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //-----------------------------------------------------
    // Ball movement logic
    ballPosition.x += ballSpeed.x
    ballPosition.y += ballSpeed.y

    // Check walls collision for bouncing
    if (ballPosition.x >= (Float(renderTextureWidth) - ballRadius)) || (ballPosition.x <= ballRadius) { ballSpeed.x *= -1.0 }
    if (ballPosition.y >= (Float(renderTextureHeight) - ballRadius)) || (ballPosition.y <= ballRadius) { ballSpeed.y *= -1.0 }

    // Render texture rotation
    rotation += 0.5
    //-----------------------------------------------------

    // Draw
    //-----------------------------------------------------
    // Draw our scene to the render texture
    BeginTextureMode(target)

        ClearBackground(.skyBlue)

        DrawRectangle(0, 0, 20, 20, .red)
        DrawCircleV(ballPosition, Float(ballRadius), .maroon)

    EndTextureMode()

    // Draw render texture to main framebuffer
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw our render texture with rotation applied
        // NOTE 1: We set the origin of the texture to the center of the render texture
        // NOTE 2: We flip vertically the texture setting negative source rectangle height
        DrawTexturePro(target.texture, Rectangle(x: 0, y: 0, width: Float(target.texture.width), height: Float(-target.texture.height)), Rectangle(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0, width: Float(target.texture.width), height: Float(target.texture.height)), Vector2(x: Float(target.texture.width)/2.0, y: Float(target.texture.height)/2.0), rotation, .white)

        DrawText("DRAWING BOUNCING BALL INSIDE RENDER TEXTURE!", 10, screenHeight - 40, 20, .black)

        DrawFPS(10, 10)

    EndDrawing()
    //-----------------------------------------------------
}

// De-Initialization
//---------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//----------------------------------------------------------
