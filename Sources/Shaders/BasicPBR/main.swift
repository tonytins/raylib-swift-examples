/*******************************************************************************************
*
*   raylib [shaders] example - basic pbr
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 5.0, last time updated with raylib 5.5
*
*   Example contributed by Afan OLOVCIC (@_DevDad) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 Afan OLOVCIC (@_DevDad)
*
*   Model: "Old Rusty Car" (https://skfb.ly/LxRy) by Renafox,
*   licensed under Creative Commons Attribution-NonCommercial
*   (http://creativecommons.org/licenses/by-nc/4.0/)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_basic_pbr.c.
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

let MAX_LIGHTS = 4  // Max dynamic lights supported by shader

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Light type
enum LightType: Int32 {
    case directional = 0
    case point
    case spot
}

// Light data
struct Light {
    var type: LightType = .directional
    // C stores this as an int, 0 or 1; UpdateLight() sends it as one
    var enabled = false
    var position: Vector3 = Vector3()
    var target: Vector3 = Vector3()
    var color: [Float] = [0, 0, 0, 0]
    var intensity: Float = 0

    // Shader light parameters locations
    var typeLoc: Int = 0
    var enabledLoc: Int = 0
    var positionLoc: Int = 0
    var targetLoc: Int = 0
    var colorLoc: Int = 0
    var intensityLoc: Int = 0
}

//----------------------------------------------------------------------------------
// Global Variables Definition
//----------------------------------------------------------------------------------
var lightCount = 0  // Current number of dynamic lights that have been created

//----------------------------------------------------------------------------------
// Module Functions Declaration
//----------------------------------------------------------------------------------
// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - basic pbr")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 2.0, y: 2.0, z: 6.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.5, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load PBR shader and setup all required locations
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/pbr.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/pbr.fs"))
shader.locs[Int(ShaderLocationIndex.mapAlbedo.rawValue)] = Int32(GetShaderLocation(shader, "albedoMap"))
// WARNING: Metalness, roughness, and ambient occlusion are all packed into a MRA texture
// They are passed as to the SHADER_LOC_MAP_METALNESS location for convenience,
// shader already takes care of it accordingly
shader.locs[Int(ShaderLocationIndex.mapMetalness.rawValue)] = Int32(GetShaderLocation(shader, "mraMap"))
shader.locs[Int(ShaderLocationIndex.mapNormal.rawValue)] = Int32(GetShaderLocation(shader, "normalMap"))
// WARNING: Similar to the MRA map, the emissive map packs different information
// into a single texture: it stores height and emission data
// It is binded to SHADER_LOC_MAP_EMISSION location an properly processed on shader
shader.locs[Int(ShaderLocationIndex.mapEmission.rawValue)] = Int32(GetShaderLocation(shader, "emissiveMap"))
shader.locs[Int(ShaderLocationIndex.colorDiffuse.rawValue)] = Int32(GetShaderLocation(shader, "albedoColor"))

// Setup additional required shader locations, including lights data
shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shader, "viewPos"))
let lightCountLoc: Int = GetShaderLocation(shader, "numOfLights")
var maxLightCount = Int32(MAX_LIGHTS)
SetShaderValue(shader, lightCountLoc, &maxLightCount, .int)

// Setup ambient color and intensity parameters
var ambientIntensity: Float = 0.02
let ambientColor: Color = Color(r: 26, g: 32, b: 135, a: 255)
var ambientColorNormalized: Vector3 = Vector3(x: Float(ambientColor.r)/255.0, y: Float(ambientColor.g)/255.0, z: Float(ambientColor.b)/255.0)
SetShaderValue(shader, GetShaderLocation(shader, "ambientColor"), &ambientColorNormalized, .vec3)
SetShaderValue(shader, GetShaderLocation(shader, "ambient"), &ambientIntensity, .float)

// Get location for shader parameters that can be modified in real time
let metallicValueLoc: Int = GetShaderLocation(shader, "metallicValue")
let roughnessValueLoc: Int = GetShaderLocation(shader, "roughnessValue")
let emissiveIntensityLoc: Int = GetShaderLocation(shader, "emissivePower")
let emissiveColorLoc: Int = GetShaderLocation(shader, "emissiveColor")
let textureTilingLoc: Int = GetShaderLocation(shader, "tiling")

// Load old car model using PBR maps and shader
// WARNING: We know this model consists of a single model.meshes[0] and
// that model.materials[0] is by default assigned to that mesh
// There could be more complex models consisting of multiple meshes and
// multiple materials defined for those meshes... but always 1 mesh = 1 material
var car: Model = LoadModel(resourcePath("models/old_car_new.glb"))

// Assign already setup PBR shader to model.materials[0], used by models.meshes[0]
car.materials[0].shader = shader

// Setup materials[0].maps default parameters
car.materials[0].maps[Int(MaterialMapIndex.albedo.rawValue)].color = Color.white
car.materials[0].maps[Int(MaterialMapIndex.metalness.rawValue)].value = 1.0
car.materials[0].maps[Int(MaterialMapIndex.roughness.rawValue)].value = 0.0
car.materials[0].maps[Int(MaterialMapIndex.occlusion.rawValue)].value = 1.0
car.materials[0].maps[Int(MaterialMapIndex.emission.rawValue)].color = Color(r: 255, g: 162, b: 0, a: 255)

// Setup materials[0].maps default textures
car.materials[0].maps[Int(MaterialMapIndex.albedo.rawValue)].texture = LoadTexture(resourcePath("old_car_d.png"))
car.materials[0].maps[Int(MaterialMapIndex.metalness.rawValue)].texture = LoadTexture(resourcePath("old_car_mra.png"))
car.materials[0].maps[Int(MaterialMapIndex.normal.rawValue)].texture = LoadTexture(resourcePath("old_car_n.png"))
car.materials[0].maps[Int(MaterialMapIndex.emission.rawValue)].texture = LoadTexture(resourcePath("old_car_e.png"))

// Load floor model mesh and assign material parameters
// NOTE: A basic plane shape can be generated instead of being loaded from a model file
var floor: Model = LoadModel(resourcePath("models/plane.glb"))
//Mesh floorMesh = GenMeshPlane(10, 10, 10, 10);
//GenMeshTangents(&floorMesh);      // TODO: Review tangents generation
//Model floor = LoadModelFromMesh(floorMesh);

// Assign material shader for our floor model, same PBR shader
floor.materials[0].shader = shader

floor.materials[0].maps[Int(MaterialMapIndex.albedo.rawValue)].color = Color.white
floor.materials[0].maps[Int(MaterialMapIndex.metalness.rawValue)].value = 0.8
floor.materials[0].maps[Int(MaterialMapIndex.roughness.rawValue)].value = 0.1
floor.materials[0].maps[Int(MaterialMapIndex.occlusion.rawValue)].value = 1.0
floor.materials[0].maps[Int(MaterialMapIndex.emission.rawValue)].color = Color.black

floor.materials[0].maps[Int(MaterialMapIndex.albedo.rawValue)].texture = LoadTexture(resourcePath("road_a.png"))
floor.materials[0].maps[Int(MaterialMapIndex.metalness.rawValue)].texture = LoadTexture(resourcePath("road_mra.png"))
floor.materials[0].maps[Int(MaterialMapIndex.normal.rawValue)].texture = LoadTexture(resourcePath("road_n.png"))

// Models texture tiling parameter can be stored in the Material struct if required (CURRENTLY NOT USED)
// NOTE: Material.params[4] are available for generic parameters storage (float)
var carTextureTiling: Vector2 = Vector2(x: 0.5, y: 0.5)
var floorTextureTiling: Vector2 = Vector2(x: 0.5, y: 0.5)

// Create some lights
var lights = [Light](repeating: Light(), count: MAX_LIGHTS)
lights[0] = CreateLight(.point, Vector3(x: -1.0, y: 1.0, z: -2.0), Vector3(x: 0.0, y: 0.0, z: 0.0), .yellow, 4.0, shader)
lights[1] = CreateLight(.point, Vector3(x: 2.0, y: 1.0, z: 1.0), Vector3(x: 0.0, y: 0.0, z: 0.0), .green, 3.3, shader)
lights[2] = CreateLight(.point, Vector3(x: -2.0, y: 1.0, z: 1.0), Vector3(x: 0.0, y: 0.0, z: 0.0), .red, 8.3, shader)
lights[3] = CreateLight(.point, Vector3(x: 1.0, y: 1.0, z: -2.0), Vector3(x: 0.0, y: 0.0, z: 0.0), .blue, 2.0, shader)

// Setup material texture maps usage in shader
// NOTE: By default, the texture maps are always used
var usage: Int32 = 1
SetShaderValue(shader, GetShaderLocation(shader, "useTexAlbedo"), &usage, .int)
SetShaderValue(shader, GetShaderLocation(shader, "useTexNormal"), &usage, .int)
SetShaderValue(shader, GetShaderLocation(shader, "useTexMRA"), &usage, .int)
SetShaderValue(shader, GetShaderLocation(shader, "useTexEmissive"), &usage, .int)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Update the shader with the camera view vector (points towards { 0.0f, 0.0f, 0.0f })
    let cameraPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    SetShaderValue(shader, Int(shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), cameraPos, .vec3)

    // Check key inputs to enable/disable lights
    if IsKeyPressed(.one) { lights[2].enabled = !lights[2].enabled }
    if IsKeyPressed(.two) { lights[1].enabled = !lights[1].enabled }
    if IsKeyPressed(.three) { lights[3].enabled = !lights[3].enabled }
    if IsKeyPressed(.four) { lights[0].enabled = !lights[0].enabled }

    // Update light values on shader (actually, only enable/disable them)
    for i in 0..<MAX_LIGHTS { UpdateLight(shader, lights[i]) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.black)

        BeginMode3D(camera)

            // Set floor model texture tiling and emissive color parameters on shader
            SetShaderValue(shader, textureTilingLoc, &floorTextureTiling, .vec2)
            var floorEmissiveColor: Vector4 = ColorNormalize(floor.materials[0].maps[Int(MaterialMapIndex.emission.rawValue)].color)
            SetShaderValue(shader, emissiveColorLoc, &floorEmissiveColor, .vec4)

            // Set floor metallic and roughness values
            SetShaderValue(shader, metallicValueLoc, &floor.materials[0].maps[Int(MaterialMapIndex.metalness.rawValue)].value, .float)
            SetShaderValue(shader, roughnessValueLoc, &floor.materials[0].maps[Int(MaterialMapIndex.roughness.rawValue)].value, .float)

            DrawModel(floor, Vector3(x: 0.0, y: 0.0, z: 0.0), 5.0, .white)  // Draw floor model

            // Set old car model texture tiling, emissive color and emissive intensity parameters on shader
            SetShaderValue(shader, textureTilingLoc, &carTextureTiling, .vec2)
            var carEmissiveColor: Vector4 = ColorNormalize(car.materials[0].maps[Int(MaterialMapIndex.emission.rawValue)].color)
            SetShaderValue(shader, emissiveColorLoc, &carEmissiveColor, .vec4)
            var emissiveIntensity: Float = 0.01
            SetShaderValue(shader, emissiveIntensityLoc, &emissiveIntensity, .float)

            // Set old car metallic and roughness values
            SetShaderValue(shader, metallicValueLoc, &car.materials[0].maps[Int(MaterialMapIndex.metalness.rawValue)].value, .float)
            SetShaderValue(shader, roughnessValueLoc, &car.materials[0].maps[Int(MaterialMapIndex.roughness.rawValue)].value, .float)

            DrawModel(car, Vector3(x: 0.0, y: 0.0, z: 0.0), 0.25, .white)  // Draw car model

            // Draw spheres to show the lights positions
            for i in 0..<MAX_LIGHTS {
                let lightColor: Color = Color(r: UInt8(lights[i].color[0]*255), g: UInt8(lights[i].color[1]*255), b: UInt8(lights[i].color[2]*255), a: UInt8(lights[i].color[3]*255))

                if lights[i].enabled { DrawSphereEx(lights[i].position, 0.2, 8, 8, lightColor) }
                else { DrawSphereWires(lights[i].position, 0.2, 8, 8, ColorAlpha(lightColor, 0.3)) }
            }

        EndMode3D()

        DrawText("Toggle lights: [1][2][3][4]", 10, 40, 20, .lightGray)

        DrawText("(c) Old Rusty Car model by Renafox (https://skfb.ly/LxRy)", screenWidth - 320, screenHeight - 20, 10, .lightGray)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
// Unbind (disconnect) shader from car.material[0]
// to avoid UnloadMaterial() trying to unload it automatically
car.materials[0].shader = Shader()
UnloadMaterial(car.materials[0])
car.materials[0].maps = nil
UnloadModel(car)

floor.materials[0].shader = Shader()
UnloadMaterial(floor.materials[0])
floor.materials[0].maps = nil
UnloadModel(floor)

UnloadShader(shader)  // Unload Shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Create light with provided data
// NOTE: It updated the global lightCount and it's limited to MAX_LIGHTS
@MainActor
func CreateLight(_ type: LightType, _ position: Vector3, _ target: Vector3, _ color: Color, _ intensity: Float, _ shader: Shader) -> Light {
    var light = Light()

    if lightCount < MAX_LIGHTS {
        light.enabled = true
        light.type = type
        light.position = position
        light.target = target
        light.color[0] = Float(color.r)/255.0
        light.color[1] = Float(color.g)/255.0
        light.color[2] = Float(color.b)/255.0
        light.color[3] = Float(color.a)/255.0
        light.intensity = intensity

        // NOTE: Shader parameters names for lights must match the requested ones
        light.enabledLoc = GetShaderLocation(shader, "lights[\(lightCount)].enabled")
        light.typeLoc = GetShaderLocation(shader, "lights[\(lightCount)].type")
        light.positionLoc = GetShaderLocation(shader, "lights[\(lightCount)].position")
        light.targetLoc = GetShaderLocation(shader, "lights[\(lightCount)].target")
        light.colorLoc = GetShaderLocation(shader, "lights[\(lightCount)].color")
        light.intensityLoc = GetShaderLocation(shader, "lights[\(lightCount)].intensity")

        UpdateLight(shader, light)

        lightCount += 1
    }

    return light
}

// Send light properties to shader
// NOTE: Light shader locations should be available
func UpdateLight(_ shader: Shader, _ light: Light) {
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
    SetShaderValue(shader, light.colorLoc, light.color, .vec4)
    var intensity = light.intensity
    SetShaderValue(shader, light.intensityLoc, &intensity, .float)
}
