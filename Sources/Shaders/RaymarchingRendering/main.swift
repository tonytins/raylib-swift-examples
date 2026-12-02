/*******************************************************************************************
*
*   raylib [shaders] example - raymarching rendering
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: This example requires raylib OpenGL 3.3 for shaders support and only #version 330
*         is currently supported. OpenGL ES 2.0 platforms are not supported at the moment
*
*   Example originally created with raylib 2.0, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2018-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_raymarching_rendering.c.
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

SetConfigFlags(.windowResizable)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - raymarching rendering")

var camera = Camera()
camera.position = Vector3(x: 2.5, y: 2.5, z: 3.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.7)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 65.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load raymarching shader
// NOTE: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/raymarching.fs"))

// Get shader locations for required uniforms
let viewEyeLoc: Int = GetShaderLocation(shader, "viewEye")
let viewCenterLoc: Int = GetShaderLocation(shader, "viewCenter")
let runTimeLoc: Int = GetShaderLocation(shader, "runTime")
let resolutionLoc: Int = GetShaderLocation(shader, "resolution")
var resolution: [Float] = [Float(screenWidth), Float(screenHeight)]
SetShaderValue(shader, resolutionLoc, resolution, .vec2)

var runTime: Float = 0.0

DisableCursor()  // Limit cursor to relative movement inside the window
SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .firstPerson)
    let cameraPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    let cameraTarget: [Float] = [camera.target.x, camera.target.y, camera.target.z]

    let deltaTime: Float = GetFrameTime()
    runTime += deltaTime

    // Set shader required uniform values
    SetShaderValue(shader, viewEyeLoc, cameraPos, .vec3)
    SetShaderValue(shader, viewCenterLoc, cameraTarget, .vec3)
    SetShaderValue(shader, runTimeLoc, &runTime, .float)

    // Check if screen is resized
    if IsWindowResized() {
        resolution[0] = Float(GetScreenWidth())
        resolution[1] = Float(GetScreenHeight())
        SetShaderValue(shader, resolutionLoc, resolution, .vec2)
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // We only draw a white full-screen rectangle,
        // frame is generated in shader using raymarching
        BeginShaderMode(shader)
            DrawRectangle(0, 0, GetScreenWidth(), GetScreenHeight(), .white)
        EndShaderMode()

        DrawText("(c) Raymarching shader by Iñigo Quilez. MIT License.", GetScreenWidth() - 280, GetScreenHeight() - 20, 10, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
