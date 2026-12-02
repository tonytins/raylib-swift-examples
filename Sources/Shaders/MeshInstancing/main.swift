/*******************************************************************************************
*
*   raylib [shaders] example - mesh instancing
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 3.7, last time updated with raylib 4.2
*
*   Example contributed by seanpringle (@seanpringle) and reviewed by Max (@moliad) and Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2020-2025 seanpringle (@seanpringle), Max (@moliad) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_mesh_instancing.c.
*   Altered from the original: translated from C to Swift; rlights.h is ported into this
*   file; resources are found through the example's SwiftPM bundle instead of the working
*   directory; only the desktop (GLSL 330) shaders are included; its materials and mesh
*   are unloaded.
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

let MAX_INSTANCES = 10000

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - mesh instancing")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: -125.0, y: 125.0, z: -125.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Define mesh to be instanced
let cube: Mesh = GenMeshCube(1.0, 1.0, 1.0)

// Define transforms to be uploaded to GPU for instances
// C allocates these with RL_CALLOC(); a Swift array passes to DrawMeshInstanced() the same way
var transforms = Array(repeating: Matrix(), count: MAX_INSTANCES)  // Pre-multiplied transformations passed to rlgl

// Translate and rotate cubes randomly
for i in 0..<MAX_INSTANCES {
    let translation: Matrix = MatrixTranslate(Float(GetRandomValue(-50, 50)), Float(GetRandomValue(-50, 50)), Float(GetRandomValue(-50, 50)))
    let axis: Vector3 = Vector3Normalize(Vector3(x: Float(GetRandomValue(0, 360)), y: Float(GetRandomValue(0, 360)), z: Float(GetRandomValue(0, 360))))
    let angle: Float = Float(GetRandomValue(0, 180))*DEG2RAD
    let rotation: Matrix = MatrixRotate(axis, angle)

    transforms[i] = MatrixMultiply(rotation, translation)
}

// Load lighting shader
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/lighting_instancing.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/lighting.fs"))
// Get shader locations
shader.locs[Int(ShaderLocationIndex.matrixMvp.rawValue)] = Int32(GetShaderLocation(shader, "mvp"))
shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shader, "viewPos"))

// Set shader value: ambient light level
let ambientLoc: Int = GetShaderLocation(shader, "ambient")
SetShaderValue(shader, ambientLoc, [0.2, 0.2, 0.2, 1.0] as [Float], .vec4)

// Create one light
_ = CreateLight(.directional, Vector3(x: 50.0, y: 50.0, z: 0.0), Vector3Zero(), .white, shader)

// NOTE: We are assigning the intancing shader to material.shader
// to be used on mesh drawing with DrawMeshInstanced()
var matInstances: Material = LoadMaterialDefault()
matInstances.shader = shader
matInstances.maps[MATERIAL_MAP_DIFFUSE].color = Color.red

// Load default material (using raylib intenral default shader) for non-instanced mesh drawing
// WARNING: Default shader enables vertex color attribute BUT GenMeshCube() does not generate vertex colors, so,
// when drawing the color attribute is disabled and a default color value is provided as input for thevertex attribute
let matDefault: Material = LoadMaterialDefault()
matDefault.maps[MATERIAL_MAP_DIFFUSE].color = Color.blue

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Update the light shader with the camera view position
    let cameraPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    SetShaderValue(shader, Int(shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), cameraPos, .vec3)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            // Draw cube mesh with default material (BLUE)
            DrawMesh(cube, matDefault, MatrixTranslate(-10.0, 0.0, 0.0))

            // Draw meshes instanced using material containing instancing shader (RED + lighting),
            // transforms[] for the instances should be provided, they are dynamically
            // updated in GPU every frame, so we can animate the different mesh instances
            DrawMeshInstanced(cube, matInstances, transforms, MAX_INSTANCES)

            // Draw cube mesh with default material (BLUE)
            DrawMesh(cube, matDefault, MatrixTranslate(10.0, 0.0, 0.0))

        EndMode3D()

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
// The transforms array is freed by Swift

// C leaves these loaded; UnloadMaterial() also unloads matInstances' shader
UnloadMaterial(matInstances)
UnloadMaterial(matDefault)
UnloadMesh(cube)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
