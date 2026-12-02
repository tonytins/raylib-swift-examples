/*******************************************************************************************
*
*   raylib [shaders] example - vertex displacement
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 5.0, last time updated with raylib 4.5
*
*   Example contributed by Alex ZH (@ZzzhHe) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 Alex ZH (@ZzzhHe)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_vertex_displacement.c.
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

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - vertex displacement")

// set up camera
var camera = Camera()
camera.position = Vector3(x: 20.0, y: 5.0, z: -20.0)
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 60.0
camera.projection = .perspective

// Load vertex and fragment shaders
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/vertex_displacement.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/vertex_displacement.fs"))

// Load perlin noise texture
let perlinNoiseImage: Image = GenImagePerlinNoise(512, 512, 0, 0, 1.0)
let perlinNoiseMap: Texture = LoadTextureFromImage(perlinNoiseImage)
UnloadImage(perlinNoiseImage)

// Set shader uniform location
let perlinNoiseMapLoc: Int = GetShaderLocation(shader, "perlinNoiseMap")
rlEnableShader(shader.id)
rlActiveTextureSlot(1)
rlEnableTexture(perlinNoiseMap.id)
rlSetUniformSampler(Int32(perlinNoiseMapLoc), 1)

// Create a plane mesh and model
let planeMesh: Mesh = GenMeshPlane(50, 50, 50, 50)
let planeModel: Model = LoadModelFromMesh(planeMesh)
// Set plane model material
planeModel.materials[0].shader = shader

var time: Float = 0.0

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .free)  // Update camera

    time += GetFrameTime()  // Update time variable
    SetShaderValue(shader, GetShaderLocation(shader, "time"), &time, .float)  // Send time value to shader

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            BeginShaderMode(shader)
                // Draw plane model
                DrawModel(planeModel, Vector3(x: 0.0, y: 0.0, z: 0.0), 1.0, Color(r: 255, g: 255, b: 255, a: 255))
            EndShaderMode()

        EndMode3D()

        DrawText("Vertex displacement", 10, 10, 20, .darkGray)
        DrawFPS(10, 40)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)
UnloadModel(planeModel)
UnloadTexture(perlinNoiseMap)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
