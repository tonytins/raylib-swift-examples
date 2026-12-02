/*******************************************************************************************
*
*   raylib [shaders] example - shadowmap rendering
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 5.0, last time updated with raylib 5.0
*
*   Example contributed by TheManTheMythTheGameDev (@TheManTheMythTheGameDev) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2023-2025 TheManTheMythTheGameDev (@TheManTheMythTheGameDev)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_shadowmap_rendering.c.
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

let SHADOWMAP_RESOLUTION = 1024

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

// Shadows are a HUGE topic, and this example shows an extremely simple implementation of the shadowmapping algorithm,
// which is the industry standard for shadows. This algorithm can be extended in a ridiculous number of ways to improve
// realism and also adapt it for different scenes. This is pretty much the simplest possible implementation

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - shadowmap rendering")

var camera: Camera3D = Camera3D()
camera.position = Vector3(x: 10.0, y: 10.0, z: 10.0)
camera.target = Vector3Zero()
camera.projection = .perspective
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 45.0

let shadowShader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/shadowmap.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/shadowmap.fs"))
shadowShader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shadowShader, "viewPos"))

var lightDir: Vector3 = Vector3Normalize(Vector3(x: 0.35, y: -1.0, z: -0.35))
let lightColor = Color.white
var lightColorNormalized: Vector4 = ColorNormalize(lightColor)
let lightDirLoc: Int = GetShaderLocation(shadowShader, "lightDir")
let lightColLoc: Int = GetShaderLocation(shadowShader, "lightColor")
SetShaderValue(shadowShader, lightDirLoc, &lightDir, .vec3)
SetShaderValue(shadowShader, lightColLoc, &lightColorNormalized, .vec4)
let ambientLoc: Int = GetShaderLocation(shadowShader, "ambient")
let ambient: [Float] = [0.1, 0.1, 0.1, 1.0]
SetShaderValue(shadowShader, ambientLoc, ambient, .vec4)
let lightVPLoc: Int = GetShaderLocation(shadowShader, "lightVP")
let shadowMapLoc: Int = GetShaderLocation(shadowShader, "shadowMap")
var shadowMapResolution = Int32(SHADOWMAP_RESOLUTION)
SetShaderValue(shadowShader, GetShaderLocation(shadowShader, "shadowMapResolution"), &shadowMapResolution, .int)

let cube: Model = LoadModelFromMesh(GenMeshCube(1.0, 1.0, 1.0))
cube.materials[0].shader = shadowShader
let robot: Model = LoadModel(resourcePath("models/robot.glb"))
for i in 0..<Int(robot.materialCount) { robot.materials[i].shader = shadowShader }

// LoadModelAnimations writes the count through an int pointer, so it's an Int32
var animCount: Int32 = 0
guard let anims = LoadModelAnimations(resourcePath("models/robot.glb"), &animCount), animCount > 0 else {
    fatalError("Couldn't load animations from models/robot.glb")
}

let shadowMap: RenderTexture2D = LoadShadowmapRenderTexture(SHADOWMAP_RESOLUTION, SHADOWMAP_RESOLUTION)

// For the shadowmapping algorithm, we will be rendering everything from the light's point of view
var lightCamera = Camera3D()
lightCamera.position = Vector3Scale(lightDir, -15.0)
lightCamera.target = Vector3Zero()
lightCamera.projection = .orthographic  // Use an orthographic projection for directional lights
lightCamera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
lightCamera.fovy = 20.0

var frameCounter = 0

// Store the light matrices
var lightView = Matrix()
var lightProj = Matrix()
var lightViewProj = Matrix()
var textureActiveSlot: Int32 = 10  // Can be anything 0 to 15, but 0 will probably be taken up

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let deltaTime: Float = GetFrameTime()

    var cameraPos: Vector3 = camera.position
    SetShaderValue(shadowShader, Int(shadowShader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), &cameraPos, .vec3)
    UpdateCamera(&camera, .orbital)

    frameCounter += 1
    frameCounter %= Int(anims[0].keyframeCount)
    UpdateModelAnimation(robot, anims[0], Float(frameCounter))

    // Move light with arrow keys
    let cameraSpeed: Float = 0.05
    if IsKeyDown(.left) {
        if lightDir.x < 0.6 { lightDir.x += cameraSpeed*60.0*deltaTime }
    }
    if IsKeyDown(.right) {
        if lightDir.x > -0.6 { lightDir.x -= cameraSpeed*60.0*deltaTime }
    }
    if IsKeyDown(.up) {
        if lightDir.z < 0.6 { lightDir.z += cameraSpeed*60.0*deltaTime }
    }
    if IsKeyDown(.down) {
        if lightDir.z > -0.6 { lightDir.z -= cameraSpeed*60.0*deltaTime }
    }

    lightDir = Vector3Normalize(lightDir)
    lightCamera.position = Vector3Scale(lightDir, -15.0)
    SetShaderValue(shadowShader, lightDirLoc, &lightDir, .vec3)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // PASS 01: Render all objects into the shadowmap render texture
    // We record all the objects' depths (as rendered from the light source's point of view) in a buffer
    // Anything that is "visible" to the light is in light, anything that isn't is in shadow
    // We can later use the depth buffer when rendering everything from the player's point of view
    // to determine whether a given point is "visible" to the light
    BeginTextureMode(shadowMap)
        ClearBackground(.white)

        BeginMode3D(lightCamera)
            lightView = rlGetMatrixModelview()
            lightProj = rlGetMatrixProjection()
            DrawScene(cube, robot)
        EndMode3D()

    EndTextureMode()
    lightViewProj = MatrixMultiply(lightView, lightProj)

    // PASS 02: Draw the scene into main framebuffer, using the generated shadowmap
    BeginDrawing()
        ClearBackground(.rayWhite)

        SetShaderValueMatrix(shadowShader, lightVPLoc, lightViewProj)
        rlEnableShader(shadowShader.id)

        rlActiveTextureSlot(textureActiveSlot)
        rlEnableTexture(shadowMap.depth.id)
        rlSetUniform(Int32(shadowMapLoc), &textureActiveSlot, Int32(RL_SHADER_UNIFORM_INT.rawValue), 1)

        BeginMode3D(camera)
            DrawScene(cube, robot)  // Draw the same exact things as we drew in the shadowmap!
        EndMode3D()

        DrawText("Use the arrow keys to rotate the light!", 10, 10, 30, .red)
        DrawText("Shadows in raylib using the shadowmapping algorithm!", screenWidth - 280, screenHeight - 20, 10, .gray)

    EndDrawing()

    if IsKeyPressed(.f) { TakeScreenshot("shaders_shadowmap.png") }
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shadowShader)
UnloadModel(cube)
UnloadModel(robot)
UnloadModelAnimations(anims, Int(animCount))
UnloadShadowmapRenderTexture(shadowMap)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

// Load render texture for shadowmap projection
// NOTE: Load framebuffer with only a texture depth attachment,
// no color attachment required for shadowmap
func LoadShadowmapRenderTexture(_ width: Int, _ height: Int) -> RenderTexture2D {
    var target = RenderTexture2D()

    target.id = rlLoadFramebuffer()  // Load an empty framebuffer
    target.texture.width = Int32(width)
    target.texture.height = Int32(height)

    if target.id > 0 {
        rlEnableFramebuffer(target.id)

        // Create depth texture
        // NOTE: No need a color texture attachment for the shadowmap
        target.depth.id = rlLoadTextureDepth(Int32(width), Int32(height), false)
        target.depth.width = Int32(width)
        target.depth.height = Int32(height)
        // DEPTH_COMPONENT_24BIT? format is a PixelFormat in Swift, and a C enum takes any raw value
        target.depth.format = PixelFormat(rawValue: 19)!
        target.depth.mipmaps = 1

        // Attach depth texture to FBO
        rlFramebufferAttach(target.id, target.depth.id, Int32(RL_ATTACHMENT_DEPTH.rawValue), Int32(RL_ATTACHMENT_TEXTURE2D.rawValue), 0)

        // Check if fbo is complete with attachments (valid)
        // C's TRACELOG() can't be called from Swift
        if rlFramebufferComplete(target.id) { print("INFO: FBO: [ID \(target.id)] Framebuffer object created successfully") }

        rlDisableFramebuffer()
    } else { print("WARNING: FBO: Framebuffer object can not be created") }

    return target
}

// Unload shadowmap render texture from GPU memory (VRAM)
func UnloadShadowmapRenderTexture(_ target: RenderTexture2D) {
    if target.id > 0 {
        // NOTE: Depth texture/renderbuffer is automatically
        // queried and deleted before deleting framebuffer
        rlUnloadFramebuffer(target.id)
    }
}

// Draw full scene projecting shadows
// NOTE: Required  to be called several time to generate shadowmap
func DrawScene(_ cube: Model, _ robot: Model) {
    DrawModelEx(cube, Vector3Zero(), Vector3(x: 0.0, y: 1.0, z: 0.0), 0.0, Vector3(x: 10.0, y: 1.0, z: 10.0), .blue)
    DrawModelEx(cube, Vector3(x: 1.5, y: 1.0, z: -1.5), Vector3(x: 0.0, y: 1.0, z: 0.0), 0.0, Vector3One(), .white)
    DrawModelEx(robot, Vector3(x: 0.0, y: 0.5, z: 0.0), Vector3(x: 0.0, y: 1.0, z: 0.0), 0.0, Vector3(x: 1.0, y: 1.0, z: 1.0), .red)
}
