/*******************************************************************************************
*
*   raylib [shaders] example - hot reloading
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 for shaders support and only #version 330
*         is currently supported. OpenGL ES 2.0 platforms are not supported at the moment
*
*   Example originally created with raylib 3.0, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2020-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_hot_reloading.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shaders are included; it watches the shader file in its bundle and prints that file's
*   path.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - hot reloading")

// C watches resources/shaders/glsl330/reload.fs in the working directory. This watches the
// copy in the example's bundle, so edit that file (its path is printed below) to see it reload
let fragShaderFileName: String = resourcePath("shaders/glsl\(GLSL_VERSION)/reload.fs")
print("INFO: Edit \(fragShaderFileName) to reload the shader")
var fragShaderFileModTime: time_t = GetFileModTime(fragShaderFileName)

// Load raymarching shader
// NOTE: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
var shader: Shader = LoadShader(nil, fragShaderFileName)

// Get shader locations for required uniforms
var resolutionLoc: Int = GetShaderLocation(shader, "resolution")
var mouseLoc: Int = GetShaderLocation(shader, "mouse")
var timeLoc: Int = GetShaderLocation(shader, "time")

let resolution: [Float] = [Float(screenWidth), Float(screenHeight)]
SetShaderValue(shader, resolutionLoc, resolution, .vec2)

var totalTime: Float = 0.0
var shaderAutoReloading = false

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    totalTime += GetFrameTime()
    let mouse: Vector2 = GetMousePosition()
    let mousePos: [Float] = [mouse.x, mouse.y]

    // Set shader required uniform values
    SetShaderValue(shader, timeLoc, &totalTime, .float)
    SetShaderValue(shader, mouseLoc, mousePos, .vec2)

    // Hot shader reloading
    if shaderAutoReloading || (IsMouseButtonPressed(.left)) {
        let currentFragShaderModTime: time_t = GetFileModTime(fragShaderFileName)

        // Check if shader file has been modified
        if currentFragShaderModTime != fragShaderFileModTime {
            // Try reloading updated shader
            let updatedShader: Shader = LoadShader(nil, fragShaderFileName)

            if updatedShader.id != rlGetShaderIdDefault() {  // It was correctly loaded
                UnloadShader(shader)
                shader = updatedShader

                // Get shader locations for required uniforms
                resolutionLoc = GetShaderLocation(shader, "resolution")
                mouseLoc = GetShaderLocation(shader, "mouse")
                timeLoc = GetShaderLocation(shader, "time")

                // Reset required uniforms
                SetShaderValue(shader, resolutionLoc, resolution, .vec2)
            }

            fragShaderFileModTime = currentFragShaderModTime
        }
    }

    if IsKeyPressed(.a) { shaderAutoReloading = !shaderAutoReloading }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // We only draw a white full-screen rectangle, frame is generated in shader
        BeginShaderMode(shader)
            DrawRectangle(0, 0, screenWidth, screenHeight, .white)
        EndShaderMode()

        DrawText("PRESS [A] to TOGGLE SHADER AUTOLOADING: \(shaderAutoReloading ? "AUTO" : "MANUAL")", 10, 10, 10, shaderAutoReloading ? Color.red : Color.black)
        if !shaderAutoReloading { DrawText("MOUSE CLICK to SHADER RE-LOADING", 10, 30, 10, .black) }

        DrawText("Shader last modification: \(String(cString: asctime(localtime(&fragShaderFileModTime))))", 10, 430, 10, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
