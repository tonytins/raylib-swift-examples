/*******************************************************************************************
*
*   raylib [shaders] example - hybrid rendering
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 4.2, last time updated with raylib 4.2
*
*   Example contributed by Buğra Alptekin Sarı (@BugraAlptekinSari) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2022-2025 Buğra Alptekin Sarı (@BugraAlptekinSari)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_hybrid_rendering.c.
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

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// C stores these as unsigned ints; they're kept as the Int that GetShaderLocation() returns
struct RayLocs {
    var camPos = 0
    var camDir = 0
    var screenCenter = 0
}

//------------------------------------------------------------------------------------
// Module Functions Declaration
//------------------------------------------------------------------------------------

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - hybrid rendering")

// This Shader calculates pixel depth and color using raymarch
let shdrRaymarch: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/hybrid_raymarch.fs"))

// This Shader is a standard rasterization fragment shader with the addition of depth writing
// You are required to write depth for all shaders if one shader does it
let shdrRaster: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/hybrid_raster.fs"))

// Declare Struct used to store camera locs
var marchLocs = RayLocs()

// Fill the struct with shader locs
marchLocs.camPos = GetShaderLocation(shdrRaymarch, "camPos")
marchLocs.camDir = GetShaderLocation(shdrRaymarch, "camDir")
marchLocs.screenCenter = GetShaderLocation(shdrRaymarch, "screenCenter")

// Transfer screenCenter position to shader. Which is used to calculate ray direction
var screenCenter = Vector2(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0)
SetShaderValue(shdrRaymarch, marchLocs.screenCenter, &screenCenter, .vec2)

// Use Customized function to create writable depth texture buffer
var target: RenderTexture2D = LoadRenderTextureDepthTex(screenWidth, screenHeight)

// Define the camera to look into our 3d world
var camera = Camera(
    position: Vector3(x: 0.5, y: 1.0, z: 1.5),  // Camera position
    target: Vector3(x: 0.0, y: 0.5, z: 0.0),  // Camera looking at point
    up: Vector3(x: 0.0, y: 1.0, z: 0.0),  // Camera up vector (rotation towards target)
    fovy: 45.0,  // Camera field-of-view Y
    projection: .perspective  // Camera projection type
)

// Camera FOV is pre-calculated in the camera distance
let camDist: Float = 1.0/(tanf(camera.fovy*0.5*DEG2RAD))

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    // Update Camera Postion in the ray march shader
    SetShaderValue(shdrRaymarch, marchLocs.camPos, &camera.position, .vec3)

    // Update Camera Looking Vector. Vector length determines FOV
    var camDir: Vector3 = Vector3Scale(Vector3Normalize(Vector3Subtract(camera.target, camera.position)), camDist)
    SetShaderValue(shdrRaymarch, marchLocs.camDir, &camDir, .vec3)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // Draw into our custom render texture (framebuffer)
    BeginTextureMode(target)
        ClearBackground(.white)

        // Raymarch Scene
        rlEnableDepthTest()  // Manually enable Depth Test to handle multiple rendering methods
        BeginShaderMode(shdrRaymarch)
            DrawRectangleRec(Rectangle(x: 0, y: 0, width: Float(screenWidth), height: Float(screenHeight)), .white)
        EndShaderMode()

        // Rasterize Scene
        BeginMode3D(camera)
            BeginShaderMode(shdrRaster)
                DrawCubeWiresV(Vector3(x: 0.0, y: 0.5, z: 1.0), Vector3(x: 1.0, y: 1.0, z: 1.0), .red)
                DrawCubeV(Vector3(x: 0.0, y: 0.5, z: 1.0), Vector3(x: 1.0, y: 1.0, z: 1.0), .purple)
                DrawCubeWiresV(Vector3(x: 0.0, y: 0.5, z: -1.0), Vector3(x: 1.0, y: 1.0, z: 1.0), .darkGreen)
                DrawCubeV(Vector3(x: 0.0, y: 0.5, z: -1.0), Vector3(x: 1.0, y: 1.0, z: 1.0), .yellow)
                DrawGrid(10, 1.0)
            EndShaderMode()
        EndMode3D()
    EndTextureMode()

    // Draw into screen our custom render texture
    BeginDrawing()
        ClearBackground(.rayWhite)

        DrawTextureRec(target.texture, Rectangle(x: 0, y: 0, width: Float(screenWidth), height: Float(-screenHeight)), Vector2(x: 0, y: 0), .white)

        DrawFPS(10, 10)
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTextureDepthTex(target)
UnloadShader(shdrRaymarch)
UnloadShader(shdrRaster)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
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
        // DEPTH_COMPONENT_24BIT? format is a PixelFormat in Swift,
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
