/*******************************************************************************************
*
*   raylib [shaders] example - basic lighting
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3)
*
*   Example originally created with raylib 3.0, last time updated with raylib 4.2
*
*   Example contributed by Chris Camacho (@chriscamacho) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Chris Camacho (@chriscamacho) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_basic_lighting.c.
*   Altered from the original: translated from C to Swift; rlights.h is ported into this
*   file; resources are found through the example's SwiftPM bundle instead of the working
*   directory; only the desktop (GLSL 330) shaders are included.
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

//----------------------------------------------------------------------------------
// rlights.h, from raylib's examples, ported to Swift
// C includes it as a header; Swift can't, so the parts this example uses are here
//----------------------------------------------------------------------------------
let MAX_LIGHTS = 4  // Max dynamic lights supported by shader

enum LightType: Int32 {
    case directional = 0
    case point
}

struct Light {
    var type: LightType = .directional
    var enabled = false
    var position = Vector3()
    var target = Vector3()
    var color = Color()
    var attenuation: Float = 0

    // Shader locations
    var enabledLoc = 0
    var typeLoc = 0
    var positionLoc = 0
    var targetLoc = 0
    var colorLoc = 0
    var attenuationLoc = 0
}

var lightsCount = 0  // Current amount of created lights

// Create a light and get shader locations
@MainActor
func CreateLight(_ type: LightType, _ position: Vector3, _ target: Vector3, _ color: Color, _ shader: Shader) -> Light {
    var light = Light()

    if lightsCount < MAX_LIGHTS {
        light.enabled = true
        light.type = type
        light.position = position
        light.target = target
        light.color = color

        // NOTE: Lighting shader naming must be the provided ones
        light.enabledLoc = GetShaderLocation(shader, "lights[\(lightsCount)].enabled")
        light.typeLoc = GetShaderLocation(shader, "lights[\(lightsCount)].type")
        light.positionLoc = GetShaderLocation(shader, "lights[\(lightsCount)].position")
        light.targetLoc = GetShaderLocation(shader, "lights[\(lightsCount)].target")
        light.colorLoc = GetShaderLocation(shader, "lights[\(lightsCount)].color")

        UpdateLightValues(shader, light)

        lightsCount += 1
    }

    return light
}

// Send light properties to shader
func UpdateLightValues(_ shader: Shader, _ light: Light) {
    // Send to shader light enabled state and type
    // C passes its 1-byte bool as a 4-byte int uniform; this sends a whole Int32
    var enabled: Int32 = light.enabled ? 1 : 0
    var type: Int32 = light.type.rawValue
    SetShaderValue(shader, light.enabledLoc, &enabled, .int)
    SetShaderValue(shader, light.typeLoc, &type, .int)

    // Send to shader light position values
    let position: [Float] = [light.position.x, light.position.y, light.position.z]
    SetShaderValue(shader, light.positionLoc, position, .vec3)

    // Send to shader light target position values
    let target: [Float] = [light.target.x, light.target.y, light.target.z]
    SetShaderValue(shader, light.targetLoc, target, .vec3)

    // Send to shader light color values
    let color: [Float] = [Float(light.color.r)/255, Float(light.color.g)/255, Float(light.color.b)/255, Float(light.color.a)/255]
    SetShaderValue(shader, light.colorLoc, color, .vec4)
}

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shaders are copied.
let GLSL_VERSION = 330

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)  // Enable Multi Sampling Anti Aliasing 4x (if available)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - basic lighting")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 2.0, y: 4.0, z: 6.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.5, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load basic lighting shader
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/lighting.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/lighting.fs"))
// Get some required shader locations
shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shader, "viewPos"))
// NOTE: "matModel" location name is automatically assigned on shader loading,
// no need to get the location again if using that uniform name
//shader.locs[SHADER_LOC_MATRIX_MODEL] = GetShaderLocation(shader, "matModel");

// Ambient light level (some basic lighting)
let ambientLoc: Int = GetShaderLocation(shader, "ambient")
SetShaderValue(shader, ambientLoc, [0.1, 0.1, 0.1, 1.0] as [Float], .vec4)

// Create lights
var lights = [Light](repeating: Light(), count: MAX_LIGHTS)
lights[0] = CreateLight(.point, Vector3(x: -2, y: 1, z: -2), Vector3Zero(), .yellow, shader)
lights[1] = CreateLight(.point, Vector3(x: 2, y: 1, z: 2), Vector3Zero(), .red, shader)
lights[2] = CreateLight(.point, Vector3(x: -2, y: 1, z: 2), Vector3Zero(), .green, shader)
lights[3] = CreateLight(.point, Vector3(x: 2, y: 1, z: -2), Vector3Zero(), .blue, shader)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Update the shader with the camera view vector (points towards { 0.0f, 0.0f, 0.0f })
    let cameraPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    SetShaderValue(shader, Int(shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), cameraPos, .vec3)

    // Check key inputs to enable/disable lights
    if IsKeyPressed(.y) { lights[0].enabled = !lights[0].enabled }
    if IsKeyPressed(.r) { lights[1].enabled = !lights[1].enabled }
    if IsKeyPressed(.g) { lights[2].enabled = !lights[2].enabled }
    if IsKeyPressed(.b) { lights[3].enabled = !lights[3].enabled }

    // Update light values (actually, only enable/disable them)
    for i in 0..<MAX_LIGHTS { UpdateLightValues(shader, lights[i]) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            BeginShaderMode(shader)

                DrawPlane(Vector3Zero(), Vector2(x: 10.0, y: 10.0), .white)
                DrawCube(Vector3Zero(), 2.0, 4.0, 2.0, .white)

            EndShaderMode()

            // Draw spheres to show where the lights are
            for i in 0..<MAX_LIGHTS {
                if lights[i].enabled { DrawSphereEx(lights[i].position, 0.2, 8, 8, lights[i].color) }
                else { DrawSphereWires(lights[i].position, 0.2, 8, 8, ColorAlpha(lights[i].color, 0.3)) }
            }

            DrawGrid(10, 1.0)

        EndMode3D()

        DrawFPS(10, 10)

        DrawText("Use keys [Y][R][G][B] to toggle lights", 10, 40, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
