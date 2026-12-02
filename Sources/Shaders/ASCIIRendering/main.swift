/*******************************************************************************************
*
*   raylib [shaders] example - ascii rendering
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 6.0
*
*   Example contributed by Maicon Santana (@maiconpintoabreu) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Maicon Santana (@maiconpintoabreu)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_ascii_rendering.c.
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

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - ascii rendering")

// Texture to test static drawing
let fudesumi: Texture2D = LoadTexture(resourcePath("fudesumi.png"))
// Texture to test moving drawing
let raysan: Texture2D = LoadTexture(resourcePath("raysan.png"))

// Load shader to be used on postprocessing
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/ascii.fs"))

// These locations are used to send data to the GPU
let resolutionLoc: Int = GetShaderLocation(shader, "resolution")
let fontSizeLoc: Int = GetShaderLocation(shader, "fontSize")

// Set the character size for the ASCII effect
// Fontsize should be 9 or more
var fontSize: Float = 9.0

// Send the updated values to the shader
let resolution: [Float] = [Float(screenWidth), Float(screenHeight)]
SetShaderValue(shader, resolutionLoc, resolution, .vec2)

var circlePos: Vector2 = Vector2(x: 40.0, y: Float(screenHeight)*0.5)
var circleSpeed: Float = 1.0

// RenderTexture to apply the postprocessing later
let target: RenderTexture2D = LoadRenderTexture(screenWidth, screenHeight)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    circlePos.x += circleSpeed
    if (circlePos.x > 200.0) || (circlePos.x < 40.0) { circleSpeed *= -1 }  // Revert speed

    if IsKeyPressed(.left) && (fontSize > 9.0) { fontSize -= 1 }  // Reduce fontSize
    if IsKeyPressed(.right) && (fontSize < 15.0) { fontSize += 1 }  // Increase fontSize

    // Set fontsize for the shader
    SetShaderValue(shader, fontSizeLoc, &fontSize, .float)

    // Draw
    //----------------------------------------------------------------------------------
    BeginTextureMode(target)
        ClearBackground(.white)

        // Draw scene in our render texture
        DrawTexture(fudesumi, 500, -30, .white)
        DrawTextureV(raysan, circlePos, .white)
    EndTextureMode()

    BeginDrawing()
        ClearBackground(.rayWhite)

        BeginShaderMode(shader)
            // Draw the scene texture (that we rendered earlier) to the screen
            // The shader will process every pixel of this texture
            DrawTextureRec(target.texture, Rectangle(x: 0, y: 0, width: Float(target.texture.width), height: Float(-target.texture.height)), Vector2(x: 0, y: 0), .white)
        EndShaderMode()

        DrawRectangle(0, 0, screenWidth, 40, .black)
        DrawText(TextFormat("Ascii effect - FontSize:%2.0f - [Left] -1 [Right] +1 ", fontSize), 120, 10, 20, .lightGray)
        DrawFPS(10, 10)
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(target)  // Unload render texture

UnloadShader(shader)  // Unload shader
UnloadTexture(fudesumi)  // Unload texture
UnloadTexture(raysan)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
