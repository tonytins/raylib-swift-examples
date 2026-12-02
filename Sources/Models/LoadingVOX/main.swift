/*******************************************************************************************
*
*   raylib [models] example - loading vox
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 4.0, last time updated with raylib 4.0
*
*   Example contributed by Johann Nadalutti (@procfxgen) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Johann Nadalutti (@procfxgen) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_loading_vox.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory; only the desktop
*   (GLSL 330) shaders are included; rlights.h is ported into this file; the shader is
*   unloaded at the end.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads resourcePath("...") relative to the working
// directory, which only works when run from the examples/models folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

let MAX_VOX_FILES = 4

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

let voxFileNames: [String] = [
    resourcePath("models/vox/chr_knight.vox"),
    resourcePath("models/vox/chr_sword.vox"),
    resourcePath("models/vox/monu9.vox"),
    resourcePath("models/vox/fez.vox"),
]

InitWindow(screenWidth, screenHeight, "raylib [models] example - loading vox")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 10.0, y: 10.0, z: 10.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load MagicaVoxel files
var models = Array(repeating: Model(), count: MAX_VOX_FILES)

for i in 0..<MAX_VOX_FILES {
    // Load VOX file and measure time
    let t0: Double = GetTime()*1000.0
    models[i] = LoadModel(voxFileNames[i])
    let t1: Double = GetTime()*1000.0

    // C's TraceLog() can't be called from Swift
    print("INFO: [\(voxFileNames[i])] Model file loaded in \(String(format: "%.3f", t1 - t0)) ms")

    // Compute model translation matrix to center model on draw position (0, 0 , 0)
    let bb: BoundingBox = GetModelBoundingBox(models[i])
    var center = Vector3()
    center.x = bb.min.x + (((bb.max.x - bb.min.x)/2))
    center.z = bb.min.z + (((bb.max.z - bb.min.z)/2))

    let matTranslate: Matrix = MatrixTranslate(-center.x, 0, -center.z)
    models[i].transform = matTranslate
}

var currentModel = 0
let modelpos = Vector3()
var camerarot = Vector3()

// Load voxel shader
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/voxel_lighting.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/voxel_lighting.fs"))

// Get some required shader locations
shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shader, "viewPos"))
// NOTE: "matModel" location name is automatically assigned on shader loading,
// no need to get the location again if using that uniform name
//shader.locs[SHADER_LOC_MATRIX_MODEL] = GetShaderLocation(shader, "matModel");

// Ambient light level (some basic lighting)
let ambientLoc: Int = GetShaderLocation(shader, "ambient")
SetShaderValue(shader, ambientLoc, [Float(0.1), 0.1, 0.1, 1.0], .vec4)

// Assign out lighting shader to model
for i in 0..<MAX_VOX_FILES {
    for j in 0..<Int(models[i].materialCount) { models[i].materials[j].shader = shader }
}

// Create lights
var lights = Array(repeating: Light(), count: MAX_LIGHTS)
lights[0] = CreateLight(.point, Vector3(x: -20, y: 20, z: -20), Vector3Zero(), .gray, shader)
lights[1] = CreateLight(.point, Vector3(x: 20, y: -20, z: 20), Vector3Zero(), .gray, shader)
lights[2] = CreateLight(.point, Vector3(x: -20, y: 20, z: 20), Vector3Zero(), .gray, shader)
lights[3] = CreateLight(.point, Vector3(x: 20, y: -20, z: -20), Vector3Zero(), .gray, shader)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsMouseButtonDown(.middle) {
        let mouseDelta: Vector2 = GetMouseDelta()
        camerarot.x = mouseDelta.x*0.05
        camerarot.y = mouseDelta.y*0.05
    } else {
        camerarot.x = 0
        camerarot.y = 0
    }

    // Update camere movement, custom controls
    // C multiplies the key checks by 0.1 as ints; a Swift Bool isn't a number
    let forward: Float = (IsKeyDown(.w) || IsKeyDown(.up)) ? 0.1 : 0
    let backward: Float = (IsKeyDown(.s) || IsKeyDown(.down)) ? 0.1 : 0
    let right: Float = (IsKeyDown(.d) || IsKeyDown(.right)) ? 0.1 : 0
    let left: Float = (IsKeyDown(.a) || IsKeyDown(.left)) ? 0.1 : 0
    UpdateCameraPro(&camera,
        Vector3(
            x: forward - backward,  // Move forward-backward
            y: right - left,  // Move right-left
            z: 0.0  // Move up-down
        ),
        camerarot,  // Camera rotation
        GetMouseWheelMove()*(-2.0))  // Move to target (zoom)

    // Cycle between models on mouse click
    if IsMouseButtonPressed(.left) { currentModel = (currentModel + 1)%MAX_VOX_FILES }

    // Update the shader with the camera view vector (points towards { 0.0f, 0.0f, 0.0f })
    let cameraPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    SetShaderValue(shader, Int(shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), cameraPos, .vec3)

    // Update light values (actually, only enable/disable them)
    for i in 0..<MAX_LIGHTS { UpdateLightValues(shader, lights[i]) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw 3D model
        BeginMode3D(camera)
            DrawModel(models[currentModel], modelpos, 1.0, .white)
            DrawGrid(10, 1.0)

            // Draw spheres to show where the lights are
            for i in 0..<MAX_LIGHTS {
                if lights[i].enabled { DrawSphereEx(lights[i].position, 0.2, 8, 8, lights[i].color) }
                else { DrawSphereWires(lights[i].position, 0.2, 8, 8, ColorAlpha(lights[i].color, 0.3)) }
            }
        EndMode3D()

        // Display info
        DrawRectangle(10, 40, 340, 70, Fade(.skyBlue, 0.5))
        DrawRectangleLines(10, 40, 340, 70, Fade(.darkBlue, 0.5))
        DrawText("- MOUSE LEFT BUTTON: CYCLE VOX MODELS", 20, 50, 10, .blue)
        DrawText("- MOUSE MIDDLE BUTTON: ZOOM OR ROTATE CAMERA", 20, 70, 10, .blue)
        DrawText("- UP-DOWN-LEFT-RIGHT KEYS: MOVE CAMERA", 20, 90, 10, .blue)
        DrawText("VOX model file: \(String(cString: GetFileName(voxFileNames[currentModel])))", 10, 10, 20, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
// Unload models data (GPU VRAM)
for i in 0..<MAX_VOX_FILES { UnloadModel(models[i]) }
UnloadShader(shader)  // Unload shader (C doesn't; the port adds it)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
