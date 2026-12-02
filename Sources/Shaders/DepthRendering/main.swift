/*******************************************************************************************
*
*   raylib [shaders] example - depth rendering
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Luís Almeida (@luis605) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Luís Almeida (@luis605)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_depth_rendering.c.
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

//--------------------------------------------------------------------------------------
// Module Functions Declaration
//--------------------------------------------------------------------------------------

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - depth rendering")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 4.0, y: 1.0, z: 5.0)
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 45.0
camera.projection = .perspective

// Load render texture with a depth texture attached
var target: RenderTexture2D = LoadRenderTextureDepthTex(screenWidth, screenHeight)

// Load depth shader and get depth texture shader location
let depthShader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/depth_render.fs"))
let depthLoc: Int = GetShaderLocation(depthShader, "depthTexture")
let flipTextureLoc: Int = GetShaderLocation(depthShader, "flipY")
var flipY: Int32 = 1
SetShaderValue(depthShader, flipTextureLoc, &flipY, .int)  // Flip Y texture

// Load scene models
let cube: Model = LoadModelFromMesh(GenMeshCube(1.0, 1.0, 1.0))
let floor: Model = LoadModelFromMesh(GenMeshPlane(20.0, 20.0, 1, 1))

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .free)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginTextureMode(target)
        ClearBackground(.white)

        BeginMode3D(camera)
            DrawModel(cube, Vector3(x: 0.0, y: 0.0, z: 0.0), 3.0, .yellow)
            DrawModel(floor, Vector3(x: 10.0, y: 0.0, z: 2.0), 2.0, .red)
        EndMode3D()
    EndTextureMode()

    // Draw into screen (main framebuffer)
    BeginDrawing()
        ClearBackground(.rayWhite)

        BeginShaderMode(depthShader)
            SetShaderValueTexture(depthShader, depthLoc, target.depth)
            DrawTexture(target.depth, 0, 0, .white)
        EndShaderMode()

        DrawRectangle( 10, 10, 320, 93, Fade(.skyBlue, 0.5))
        DrawRectangleLines( 10, 10, 320, 93, .blue)

        DrawText("Camera Controls:", 20, 20, 10, .black)
        DrawText("- WASD to move", 40, 40, 10, .darkGray)
        DrawText("- Mouse Wheel Pressed to Pan", 40, 60, 10, .darkGray)
        DrawText("- Z to zoom to (0, 0, 0)", 40, 80, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(cube)  // Unload model
UnloadModel(floor)  // Unload model
UnloadRenderTextureDepthTex(target)
UnloadShader(depthShader)  // Unload shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//--------------------------------------------------------------------------------------
// Module Functions Definition
//--------------------------------------------------------------------------------------
// Load custom render texture, create a writable depth texture buffer
func LoadRenderTextureDepthTex(_ width: Int, _ height: Int) -> RenderTexture2D {
    var target = RenderTexture2D()

    target.id = rlLoadFramebuffer()  // Load an empty framebuffer

    if target.id > 0 {
        rlEnableFramebuffer(target.id)

        // Create color texture (default to RGBA)
        target.texture.id = rlLoadTexture(nil, Int32(width), Int32(height), Int32(PixelFormat.uncompressedR8g8b8a8.rawValue), 1)
        target.texture.width = Int32(width)
        target.texture.height = Int32(height)
        target.texture.format = .uncompressedR8g8b8a8
        target.texture.mipmaps = 1

        // Create depth texture buffer (instead of raylib default renderbuffer)
        target.depth.id = rlLoadTextureDepth(Int32(width), Int32(height), false)
        target.depth.width = Int32(width)
        target.depth.height = Int32(height)
        // DEPTH_COMPONENT_24BIT: Not defined in raylib; format is a PixelFormat in Swift,
        // and a C enum takes any raw value
        target.depth.format = PixelFormat(rawValue: 19)!
        target.depth.mipmaps = 1

        // Attach color texture and depth texture to FBO
        rlFramebufferAttach(target.id, target.texture.id, Int32(RL_ATTACHMENT_COLOR_CHANNEL0.rawValue), Int32(RL_ATTACHMENT_TEXTURE2D.rawValue), 0)
        rlFramebufferAttach(target.id, target.depth.id, Int32(RL_ATTACHMENT_DEPTH.rawValue), Int32(RL_ATTACHMENT_TEXTURE2D.rawValue), 0)

        // Check if fbo is complete with attachments (valid)
        // C's TRACELOG() can't be called from Swift
        if rlFramebufferComplete(target.id) { print("INFO: FBO: [ID \(target.id)] Framebuffer object created successfully") }

        rlDisableFramebuffer()
    } else { print("WARNING: FBO: Framebuffer object can not be created") }

    return target
}

// Unload render texture from GPU memory (VRAM)
func UnloadRenderTextureDepthTex(_ target: RenderTexture2D) {
    if target.id > 0 {
        // Color texture attached to FBO is deleted
        rlUnloadTexture(target.texture.id)
        rlUnloadTexture(target.depth.id)

        // NOTE: Depth texture is automatically
        // queried and deleted before deleting framebuffer
        rlUnloadFramebuffer(target.id)
    }
}
