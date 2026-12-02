/*******************************************************************************************
*
*   raylib [shaders] example - deferred rendering
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or OpenGL ES 3.0
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by Justin Andreas Lacoste (@27justin) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 Justin Andreas Lacoste (@27justin)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_deferred_rendering.c.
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

let MAX_CUBES = 30

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// GBuffer data
struct GBuffer {
    var framebufferId: UInt32 = 0

    var positionTextureId: UInt32 = 0
    var normalTextureId: UInt32 = 0
    var albedoSpecTextureId: UInt32 = 0

    var depthRenderbufferId: UInt32 = 0
}

// Deferred mode passes
enum DeferredMode {
    case position
    case normal
    case albedo
    case shading
}

// C draws each G-buffer texture through a Texture2D literal with only these fields set
func GBufferTexture(_ id: UInt32, _ width: Int, _ height: Int) -> Texture2D {
    var texture = Texture2D()
    texture.id = id
    texture.width = Int32(width)
    texture.height = Int32(height)
    return texture
}

// Initialization
// -------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - deferred rendering")

var camera = Camera()
camera.position = Vector3(x: 5.0, y: 4.0, z: 5.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 60.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load plane model from a generated mesh
let model: Model = LoadModelFromMesh(GenMeshPlane(10.0, 10.0, 3, 3))
let cube: Model = LoadModelFromMesh(GenMeshCube(2.0, 2.0, 2.0))

// Load geometry buffer (G-buffer) shader and deferred shader
let gbufferShader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/gbuffer.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/gbuffer.fs"))

let deferredShader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/deferred_shading.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/deferred_shading.fs"))
deferredShader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(deferredShader, "viewPosition"))

// Initialize the G-buffer
var gBuffer = GBuffer()
gBuffer.framebufferId = rlLoadFramebuffer()
// C's TraceLog() can't be called from Swift
if gBuffer.framebufferId == 0 { print("WARNING: Failed to create framebufferId") }

rlEnableFramebuffer(gBuffer.framebufferId)

// NOTE: Vertex positions are stored in a texture for simplicity. A better approach would use a depth texture
// (instead of a detph renderbuffer) to reconstruct world positions in the final render shader via clip-space position,
// depth, and the inverse view/projection matrices

// 16-bit precision ensures OpenGL ES 3 compatibility, though it may lack precision for real scenarios
// But as mentioned above, the positions could be reconstructed instead of stored. If not targeting OpenGL ES
// and you wish to maintain this approach, consider using `RL_PIXELFORMAT_UNCOMPRESSED_R32G32B32`
gBuffer.positionTextureId = rlLoadTexture(nil, Int32(screenWidth), Int32(screenHeight), Int32(RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16.rawValue), 1)

// Similarly, 16-bit precision is used for normals ensures OpenGL ES 3 compatibility
// This is generally sufficient, but a 16-bit fixed-point format offer a better uniform precision in all orientations
gBuffer.normalTextureId = rlLoadTexture(nil, Int32(screenWidth), Int32(screenHeight), Int32(RL_PIXELFORMAT_UNCOMPRESSED_R16G16B16.rawValue), 1)

// Albedo (diffuse color) and specular strength can be combined into one texture
// The color in RGB, and the specular strength in the alpha channel
gBuffer.albedoSpecTextureId = rlLoadTexture(nil, Int32(screenWidth), Int32(screenHeight), Int32(RL_PIXELFORMAT_UNCOMPRESSED_R8G8B8A8.rawValue), 1)

// Activate the draw buffers for our framebufferId
rlActiveDrawBuffers(3)

// Now we attach our textures to the framebufferId
rlFramebufferAttach(gBuffer.framebufferId, gBuffer.positionTextureId, Int32(RL_ATTACHMENT_COLOR_CHANNEL0.rawValue), Int32(RL_ATTACHMENT_TEXTURE2D.rawValue), 0)
rlFramebufferAttach(gBuffer.framebufferId, gBuffer.normalTextureId, Int32(RL_ATTACHMENT_COLOR_CHANNEL1.rawValue), Int32(RL_ATTACHMENT_TEXTURE2D.rawValue), 0)
rlFramebufferAttach(gBuffer.framebufferId, gBuffer.albedoSpecTextureId, Int32(RL_ATTACHMENT_COLOR_CHANNEL2.rawValue), Int32(RL_ATTACHMENT_TEXTURE2D.rawValue), 0)

// Finally we attach the depth buffer
gBuffer.depthRenderbufferId = rlLoadTextureDepth(Int32(screenWidth), Int32(screenHeight), true)
rlFramebufferAttach(gBuffer.framebufferId, gBuffer.depthRenderbufferId, Int32(RL_ATTACHMENT_DEPTH.rawValue), Int32(RL_ATTACHMENT_RENDERBUFFER.rawValue), 0)

// Make sure our framebufferId is complete
// NOTE: rlFramebufferComplete() automatically unbinds the framebufferId, so we don't have to rlDisableFramebuffer() here
if !rlFramebufferComplete(gBuffer.framebufferId) { print("WARNING: Framebuffer is not complete") }

// Now we initialize the sampler2D uniform's in the deferred shader
// We do this by setting the uniform's values to the texture units that
// we later bind our g-buffer textures to
rlEnableShader(deferredShader.id)
// rlActiveTextureSlot() and the sampler uniforms take a C int, so these are Int32s
var texUnitPosition: Int32 = 0
var texUnitNormal: Int32 = 1
var texUnitAlbedoSpec: Int32 = 2
SetShaderValue(deferredShader, Int(rlGetLocationUniform(deferredShader.id, "gPosition")), &texUnitPosition, .sampler2d)
SetShaderValue(deferredShader, Int(rlGetLocationUniform(deferredShader.id, "gNormal")), &texUnitNormal, .sampler2d)
SetShaderValue(deferredShader, Int(rlGetLocationUniform(deferredShader.id, "gAlbedoSpec")), &texUnitAlbedoSpec, .sampler2d)
rlDisableShader()

// Assign out lighting shader to model
model.materials[0].shader = gbufferShader
cube.materials[0].shader = gbufferShader

// Create lights
//--------------------------------------------------------------------------------------
var lights = [Light](repeating: Light(), count: MAX_LIGHTS)
lights[0] = CreateLight(.point, Vector3(x: -2, y: 1, z: -2), Vector3Zero(), .yellow, deferredShader)
lights[1] = CreateLight(.point, Vector3(x: 2, y: 1, z: 2), Vector3Zero(), .red, deferredShader)
lights[2] = CreateLight(.point, Vector3(x: -2, y: 1, z: 2), Vector3Zero(), .green, deferredShader)
lights[3] = CreateLight(.point, Vector3(x: 2, y: 1, z: -2), Vector3Zero(), .blue, deferredShader)

let CUBE_SCALE: Float = 0.25
var cubePositions = Array(repeating: Vector3(), count: MAX_CUBES)
var cubeRotations = Array(repeating: Float(0), count: MAX_CUBES)

for i in 0..<MAX_CUBES {
    // C uses rand()%n; Int.random(in: 0..<n) gives the same range
    cubePositions[i] = Vector3(x: Float(Int.random(in: 0..<10)) - 5, y: Float(Int.random(in: 0..<5)), z: Float(Int.random(in: 0..<10)) - 5)

    cubeRotations[i] = Float(Int.random(in: 0..<360))
}

var mode: DeferredMode = .shading

rlEnableDepthTest()

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Update the shader with the camera view vector (points towards { 0.0f, 0.0f, 0.0f })
    let cameraPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    SetShaderValue(deferredShader, Int(deferredShader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), cameraPos, .vec3)

    // Check key inputs to enable/disable lights
    if IsKeyPressed(.y) { lights[0].enabled = !lights[0].enabled }
    if IsKeyPressed(.r) { lights[1].enabled = !lights[1].enabled }
    if IsKeyPressed(.g) { lights[2].enabled = !lights[2].enabled }
    if IsKeyPressed(.b) { lights[3].enabled = !lights[3].enabled }

    // Check key inputs to switch between G-buffer textures
    if IsKeyPressed(.one) { mode = .position }
    if IsKeyPressed(.two) { mode = .normal }
    if IsKeyPressed(.three) { mode = .albedo }
    if IsKeyPressed(.four) { mode = .shading }

    // Update light values (actually, only enable/disable them)
    for i in 0..<MAX_LIGHTS { UpdateLightValues(deferredShader, lights[i]) }
    //----------------------------------------------------------------------------------

    // Draw
    // ---------------------------------------------------------------------------------
    BeginDrawing()

        // Draw to the geometry buffer by first activating it
        rlEnableFramebuffer(gBuffer.framebufferId)
        rlClearColor(0, 0, 0, 0)
        rlClearScreenBuffers()  // Clear color and depth buffer
        rlDisableColorBlend()

        BeginMode3D(camera)
            // NOTE: We have to use rlEnableShader here. `BeginShaderMode` or thus `rlSetShader`
            // will not work, as they won't immediately load the shader program
            rlEnableShader(gbufferShader.id)
                // When drawing a model here, make sure that the material's shaders are set to the gbuffer shader!
                DrawModel(model, Vector3Zero(), 1.0, .white)
                DrawModel(cube, Vector3(x: 0.0, y: 1.0, z: 0.0), 1.0, .white)

                for i in 0..<MAX_CUBES {
                    let position: Vector3 = cubePositions[i]
                    DrawModelEx(cube, position, Vector3(x: 1, y: 1, z: 1), cubeRotations[i], Vector3(x: CUBE_SCALE, y: CUBE_SCALE, z: CUBE_SCALE), .white)
                }
            rlDisableShader()
        EndMode3D()

        rlEnableColorBlend()

        // Go back to the default framebufferId (0) and draw our deferred shading
        rlDisableFramebuffer()
        rlClearScreenBuffers()  // Clear color & depth buffer

        switch mode {
            case .shading:
                BeginMode3D(camera)
                    rlDisableColorBlend()
                    rlEnableShader(deferredShader.id)
                        // Bind our g-buffer textures
                        // We are binding them to locations that we earlier set in sampler2D uniforms `gPosition`, `gNormal`,
                        // and `gAlbedoSpec`
                        rlActiveTextureSlot(texUnitPosition)
                        rlEnableTexture(gBuffer.positionTextureId)
                        rlActiveTextureSlot(texUnitNormal)
                        rlEnableTexture(gBuffer.normalTextureId)
                        rlActiveTextureSlot(texUnitAlbedoSpec)
                        rlEnableTexture(gBuffer.albedoSpecTextureId)

                        // Finally, we draw a fullscreen quad to our default framebufferId
                        // This will now be shaded using our deferred shader
                        rlLoadDrawQuad()
                    rlDisableShader()
                    rlEnableColorBlend()
                EndMode3D()

                // As a last step, we now copy over the depth buffer from our g-buffer to the default framebufferId
                rlBindFramebuffer(UInt32(RL_READ_FRAMEBUFFER), gBuffer.framebufferId)
                rlBindFramebuffer(UInt32(RL_DRAW_FRAMEBUFFER), 0)
                rlBlitFramebuffer(0, 0, Int32(screenWidth), Int32(screenHeight), 0, 0, Int32(screenWidth), Int32(screenHeight), 0x00000100)  // GL_DEPTH_BUFFER_BIT
                rlDisableFramebuffer()

                // Since our shader is now done and disabled, we can draw spheres
                // that represent light positions in default forward rendering
                BeginMode3D(camera)
                    rlEnableShader(rlGetShaderIdDefault())
                        for i in 0..<MAX_LIGHTS {
                            if lights[i].enabled { DrawSphereEx(lights[i].position, 0.2, 8, 8, lights[i].color) }
                            else { DrawSphereWires(lights[i].position, 0.2, 8, 8, ColorAlpha(lights[i].color, 0.3)) }
                        }
                    rlDisableShader()
                EndMode3D()

                DrawText("FINAL RESULT", 10, screenHeight - 30, 20, .darkGreen)
            case .position:
                DrawTextureRec(GBufferTexture(gBuffer.positionTextureId, screenWidth, screenHeight), Rectangle(x: 0, y: 0, width: Float(screenWidth), height: Float(-screenHeight)), Vector2Zero(), .rayWhite)

                DrawText("POSITION TEXTURE", 10, screenHeight - 30, 20, .darkGreen)
            case .normal:
                DrawTextureRec(GBufferTexture(gBuffer.normalTextureId, screenWidth, screenHeight), Rectangle(x: 0, y: 0, width: Float(screenWidth), height: Float(-screenHeight)), Vector2Zero(), .rayWhite)

                DrawText("NORMAL TEXTURE", 10, screenHeight - 30, 20, .darkGreen)
            case .albedo:
                DrawTextureRec(GBufferTexture(gBuffer.albedoSpecTextureId, screenWidth, screenHeight), Rectangle(x: 0, y: 0, width: Float(screenWidth), height: Float(-screenHeight)), Vector2Zero(), .rayWhite)

                DrawText("ALBEDO TEXTURE", 10, screenHeight - 30, 20, .darkGreen)
        }

        DrawText("Toggle lights keys: [Y][R][G][B]", 10, 40, 20, .darkGray)
        DrawText("Switch G-buffer textures: [1][2][3][4]", 10, 70, 20, .darkGray)

        DrawFPS(10, 10)

    EndDrawing()
    // -----------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
// Unload the models
UnloadModel(model)
UnloadModel(cube)

// Unload shaders
UnloadShader(deferredShader)
UnloadShader(gbufferShader)

// Unload geometry buffer and all attached textures
rlUnloadFramebuffer(gBuffer.framebufferId)
rlUnloadTexture(gBuffer.positionTextureId)
rlUnloadTexture(gBuffer.normalTextureId)
rlUnloadTexture(gBuffer.albedoSpecTextureId)
rlUnloadTexture(gBuffer.depthRenderbufferId)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
