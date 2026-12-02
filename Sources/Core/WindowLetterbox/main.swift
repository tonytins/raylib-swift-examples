/*******************************************************************************************
*
*   raylib [core] example - window letterbox
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 4.0
*
*   Example contributed by Anata (@anatagawa) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Anata (@anatagawa) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_window_letterbox.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let screenWidth = 800
let screenHeight = 450

// Enable config flags for resizable window and vertical synchro
SetConfigFlags([.windowResizable, .vsyncHint])
InitWindow(screenWidth, screenHeight, "raylib [core] example - window letterbox")
SetWindowMinSize(320, 240)

let gameScreenWidth = 640
let gameScreenHeight = 480

// Render texture initialization, used to hold the rendering result so we can easily resize it
let target = LoadRenderTexture(gameScreenWidth, gameScreenHeight)
SetTextureFilter(target.texture, .bilinear)  // Texture scale filter to use

var colors = Array(repeating: Color(), count: 10)
for i in 0..<10 { colors[i] = Color(r: UInt8(GetRandomValue(100, 250)), g: UInt8(GetRandomValue(50, 150)), b: UInt8(GetRandomValue(10, 100)), a: 255) }

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Compute required framebuffer scaling
    // Swift's min() stands in for the example's MIN macro.
    let scale = min(Float(GetScreenWidth())/Float(gameScreenWidth), Float(GetScreenHeight())/Float(gameScreenHeight))

    if IsKeyPressed(.space) {
        // Recalculate random colors for the bars
        for i in 0..<10 { colors[i] = Color(r: UInt8(GetRandomValue(100, 250)), g: UInt8(GetRandomValue(50, 150)), b: UInt8(GetRandomValue(10, 100)), a: 255) }
    }

    // Update virtual mouse (clamped mouse value behind game screen)
    let mouse = GetMousePosition()
    var virtualMouse = Vector2()
    virtualMouse.x = (mouse.x - (Float(GetScreenWidth()) - (Float(gameScreenWidth)*scale))*0.5)/scale
    virtualMouse.y = (mouse.y - (Float(GetScreenHeight()) - (Float(gameScreenHeight)*scale))*0.5)/scale
    virtualMouse = Vector2Clamp(virtualMouse, Vector2(x: 0, y: 0), Vector2(x: Float(gameScreenWidth), y: Float(gameScreenHeight)))

    // Apply the same transformation as the virtual mouse to the real mouse (i.e. to work with raygui)
    //SetMouseOffset(-(GetScreenWidth() - (gameScreenWidth*scale))*0.5f, -(GetScreenHeight() - (gameScreenHeight*scale))*0.5f);
    //SetMouseScale(1/scale, 1/scale);
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // Draw everything in the render texture, note this will not be rendered on screen, yet
    BeginTextureMode(target)
        ClearBackground(.rayWhite)  // Clear render texture background color

        for i in 0..<10 { DrawRectangle(0, (gameScreenHeight/10)*i, gameScreenWidth, gameScreenHeight/10, colors[i]) }

        DrawText("If executed inside a window,\nyou can resize the window,\nand see the screen scaling!", 10, 25, 20, .white)
        DrawText("Default Mouse: [\(Int(mouse.x)) , \(Int(mouse.y))]", 350, 25, 20, .green)
        DrawText("Virtual Mouse: [\(Int(virtualMouse.x)) , \(Int(virtualMouse.y))]", 350, 55, 20, .yellow)
    EndTextureMode()

    BeginDrawing()
        ClearBackground(.black)  // Clear screen background

        // Draw render texture to screen, properly scaled
        DrawTexturePro(target.texture, Rectangle(x: 0.0, y: 0.0, width: Float(target.texture.width), height: Float(-target.texture.height)), Rectangle(x: (Float(GetScreenWidth()) - (Float(gameScreenWidth)*scale))*0.5, y: (Float(GetScreenHeight()) - (Float(gameScreenHeight)*scale))*0.5, width: Float(gameScreenWidth)*scale, height: Float(gameScreenHeight)*scale), Vector2(x: 0, y: 0), 0.0, .white)
    EndDrawing()
    //--------------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(target)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
