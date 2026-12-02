/*******************************************************************************************
*
*   raylib [shaders] example - cel shading
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3)
*
*   Example contributed by Gleb A (@ggrizzly) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2026 Gleb A (@ggrizzly)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_cel_shading.c.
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

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - cel shading")

var camera = Camera()
camera.position = Vector3(x: 9.0, y: 6.0, z: 9.0)
camera.target = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 45.0
camera.projection = .perspective

// Load model
let model: Model = LoadModel(resourcePath("models/old_car_new.glb"))

// Load cel shader
let celShader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/cel.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/cel.fs"))
celShader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(celShader, "viewPos"))

// Apply cel shader to model, keep copy of default shader
let defaultShader: Shader = model.materials[0].shader
model.materials[0].shader = celShader

// numBands: controls toon quantization steps (2 = hard binary, 20 = near-smooth)
var numBands: Float = 10.0
let numBandsLoc: Int = GetShaderLocation(celShader, "numBands")
SetShaderValue(celShader, numBandsLoc, &numBands, .float)

// Inverted-hull outline shader: draws back faces extruded along normals
let outlineShader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/outline_hull.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/outline_hull.fs"))
let outlineThicknessLoc: Int = GetShaderLocation(outlineShader, "outlineThickness")

// Single directional white light, angled so toon bands are visible on the model sides.
// Spins opposite to CAMERA_ORBITAL (0.5 rad/s) so lighting changes as you watch.
var lights = [Light](repeating: Light(), count: MAX_LIGHTS)
lights[0] = CreateLight(.directional, Vector3(x: 50.0, y: 50.0, z: 50.0), Vector3Zero(), .white, celShader)

var celEnabled = true
var outlineEnabled = true

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    let cameraPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    SetShaderValue(celShader, Int(celShader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), cameraPos, .vec3)

    // [Z] Toggle cel shading on/off
    if IsKeyPressed(.z) {
        celEnabled = !celEnabled
        if celEnabled { model.materials[0].shader = celShader }  // Apply cel shader to model
        else { model.materials[0].shader = defaultShader }  // Apply default shader to model
    }

    // [C] Toggle outline on/off
    if IsKeyPressed(.c) { outlineEnabled = !outlineEnabled }

    // [Q/E] Decrease/increase toon band count (press or hold to repeat)
    if IsKeyPressed(.e) || IsKeyPressedRepeat(.e) { numBands = Clamp(numBands + 1.0, 2.0, 20.0) }
    if IsKeyPressed(.q) || IsKeyPressedRepeat(.q) { numBands = Clamp(numBands - 1.0, 2.0, 20.0) }
    SetShaderValue(celShader, numBandsLoc, &numBands, .float)

    // Spin light opposite to CAMERA_ORBITAL (0.5 rad/s), angled 45 degrees off vertical
    let t: Float = Float(GetTime())
    lights[0].position = Vector3(x: sinf(-t*0.3)*5.0, y: 5.0, z: cosf(-t*0.3)*5.0)

    for i in 0..<MAX_LIGHTS { UpdateLightValues(celShader, lights[i]) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            if outlineEnabled {
                // Outline pass: cull front faces, draw extruded back faces as silhouette
                var thickness: Float = 0.005
                SetShaderValue(outlineShader, outlineThicknessLoc, &thickness, .float)

                rlSetCullFace(Int32(RL_CULL_FACE_FRONT.rawValue))

                model.materials[0].shader = outlineShader

                DrawModel(model, Vector3Zero(), 0.75, .white)

                if celEnabled { model.materials[0].shader = celShader }  // Apply cel shader to model
                else { model.materials[0].shader = defaultShader }  // Apply default shader to model

                rlSetCullFace(Int32(RL_CULL_FACE_BACK.rawValue))
            }

            DrawModel(model, Vector3Zero(), 0.75, .white)
            DrawSphereEx(lights[0].position, 0.2, 50, 50, .yellow)  // Light position indicator
            DrawGrid(10, 10.0)

        EndMode3D()

        DrawFPS(10, 10)
        DrawText("Cel: \(celEnabled ? "ON" : "OFF")  [Z]", 10, 65, 20, celEnabled ? Color.darkGreen : Color.darkGray)
        DrawText("Outline: \(outlineEnabled ? "ON" : "OFF")  [C]", 10, 90, 20, outlineEnabled ? Color.darkGreen : Color.darkGray)
        DrawText(TextFormat("Bands: %.0f  [Q/E]", numBands), 10, 115, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(model)
UnloadShader(celShader)
UnloadShader(outlineShader)

CloseWindow()
//--------------------------------------------------------------------------------------
