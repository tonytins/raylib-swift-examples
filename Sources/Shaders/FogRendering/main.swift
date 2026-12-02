/*******************************************************************************************
*
*   raylib [shaders] example - fog rendering
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3)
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
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_fog_rendering.c.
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

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)  // Enable Multi Sampling Anti Aliasing 4x (if available)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - fog rendering")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 2.0, y: 2.0, z: 6.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.5, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load models and texture
var modelA: Model = LoadModelFromMesh(GenMeshTorus(0.4, 1.0, 16, 32))
let modelB: Model = LoadModelFromMesh(GenMeshCube(1.0, 1.0, 1.0))
let modelC: Model = LoadModelFromMesh(GenMeshSphere(0.5, 32, 32))
let texture: Texture = LoadTexture(resourcePath("texel_checker.png"))

// Assign texture to default model material
modelA.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture
modelB.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture
modelC.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture

// Load shader and set up some uniforms
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/lighting.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/fog.fs"))
shader.locs[Int(ShaderLocationIndex.matrixModel.rawValue)] = Int32(GetShaderLocation(shader, "matModel"))
shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shader, "viewPos"))

// Ambient light level
var ambient: Vector4 = Vector4(x: 0.2, y: 0.2, z: 0.2, w: 1.0)
let ambientLoc: Int = GetShaderLocation(shader, "ambient")
SetShaderValue(shader, ambientLoc, &ambient, .vec4)

var fogColor: Vector4 = ColorNormalize(.gray)
let fogColorLoc: Int = GetShaderLocation(shader, "fogColor")
SetShaderValue(shader, fogColorLoc, &fogColor, .vec4)

var fogDensity: Float = 0.15
let fogDensityLoc: Int = GetShaderLocation(shader, "fogDensity")
SetShaderValue(shader, fogDensityLoc, &fogDensity, .float)

// NOTE: All models share the same shader
modelA.materials[0].shader = shader
modelB.materials[0].shader = shader
modelC.materials[0].shader = shader

// Using just 1 point lights
_ = CreateLight(.point, Vector3(x: 0, y: 2, z: 6), Vector3Zero(), .white, shader)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    if IsKeyDown(.up) {
        fogDensity += 0.001
        if fogDensity > 1.0 { fogDensity = 1.0 }
    }

    if IsKeyDown(.down) {
        fogDensity -= 0.001
        if fogDensity < 0.0 { fogDensity = 0.0 }
    }

    SetShaderValue(shader, fogDensityLoc, &fogDensity, .float)

    // Rotate the torus
    modelA.transform = MatrixMultiply(modelA.transform, MatrixRotateX(-0.025))
    modelA.transform = MatrixMultiply(modelA.transform, MatrixRotateZ(0.012))

    // Update the light shader with the camera view position
    // C passes &camera.position.x and reads three floats from it. In Swift, &camera.position.x
    // can point at a copy of that one Float, so this passes the whole Vector3 instead
    SetShaderValue(shader, Int(shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), &camera.position, .vec3)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.gray)

        BeginMode3D(camera)

            // Draw the three models
            DrawModel(modelA, Vector3Zero(), 1.0, .white)
            DrawModel(modelB, Vector3(x: -2.6, y: 0, z: 0), 1.0, .white)
            DrawModel(modelC, Vector3(x: 2.6, y: 0, z: 0), 1.0, .white)

            for i in stride(from: -20, to: 20, by: 2) { DrawModel(modelA, Vector3(x: Float(i), y: 0, z: 2), 1.0, .white) }

        EndMode3D()

        DrawText(TextFormat("Use KEY_UP/KEY_DOWN to change fog density [%.2f]", fogDensity), 10, 10, 20, .rayWhite)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(modelA)  // Unload the model A
UnloadModel(modelB)  // Unload the model B
UnloadModel(modelC)  // Unload the model C
UnloadTexture(texture)  // Unload the texture
UnloadShader(shader)  // Unload shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
