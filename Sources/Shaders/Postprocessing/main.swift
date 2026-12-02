/*******************************************************************************************
*
*   raylib [shaders] example - postprocessing
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3), to test this example
*         on OpenGL ES 2.0 platforms (Android, Raspberry Pi, HTML5), use #version 100 shaders
*         raylib comes with shaders ready for both versions, check raylib/shaders install folder
*
*   Example originally created with raylib 1.3, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_postprocessing.c.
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

let MAX_POSTPRO_SHADERS = 12

// C names these in an enum and uses them as indexes into shaders[], stepping with ++ and --;
// Int constants keep that
let FX_GRAYSCALE = 0
let FX_POSTERIZATION = 1
let FX_DREAM_VISION = 2
let FX_PIXELIZER = 3
let FX_CROSS_HATCHING = 4
let FX_CROSS_STITCHING = 5
let FX_PREDATOR_VIEW = 6
let FX_SCANLINES = 7
let FX_FISHEYE = 8
let FX_SOBEL = 9
let FX_BLOOM = 10
let FX_BLUR = 11
//let FX_FXAA = 12

//------------------------------------------------------------------------------------
// Global Variables Definition
//------------------------------------------------------------------------------------
let postproShaderText: [String] = ["GRAYSCALE", "POSTERIZATION", "DREAM_VISION", "PIXELIZER", "CROSS_HATCHING", "CROSS_STITCHING", "PREDATOR_VIEW", "SCANLINES", "FISHEYE", "SOBEL", "BLOOM", "BLUR"]  //"FXAA"

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)  // Enable Multi Sampling Anti Aliasing 4x (if available)

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - postprocessing")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 2.0, y: 3.0, z: 2.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

let model: Model = LoadModel(resourcePath("models/church.obj"))  // Load OBJ model
let texture: Texture2D = LoadTexture(resourcePath("models/church_diffuse.png"))  // Load model texture (diffuse map)
model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set model diffuse texture

let position = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position

// Load all postpro shaders
// NOTE 1: All postpro shader use the base vertex shader (DEFAULT_VERTEX_SHADER)
// NOTE 2: We load the correct shader depending on GLSL version
var shaders = Array(repeating: Shader(), count: MAX_POSTPRO_SHADERS)

// NOTE: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
shaders[FX_GRAYSCALE] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/grayscale.fs"))
shaders[FX_POSTERIZATION] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/posterization.fs"))
shaders[FX_DREAM_VISION] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/dream_vision.fs"))
shaders[FX_PIXELIZER] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/pixelizer.fs"))
shaders[FX_CROSS_HATCHING] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/cross_hatching.fs"))
shaders[FX_CROSS_STITCHING] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/cross_stitching.fs"))
shaders[FX_PREDATOR_VIEW] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/predator.fs"))
shaders[FX_SCANLINES] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/scanlines.fs"))
shaders[FX_FISHEYE] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/fisheye.fs"))
shaders[FX_SOBEL] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/sobel.fs"))
shaders[FX_BLOOM] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/bloom.fs"))
shaders[FX_BLUR] = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/blur.fs"))

var currentShader = FX_GRAYSCALE

// Create a RenderTexture2D to be used for render to texture
let target: RenderTexture2D = LoadRenderTexture(screenWidth, screenHeight)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    if IsKeyPressed(.right) { currentShader += 1 }
    else if IsKeyPressed(.left) { currentShader -= 1 }

    if currentShader >= MAX_POSTPRO_SHADERS { currentShader = 0 }
    else if currentShader < 0 { currentShader = MAX_POSTPRO_SHADERS - 1 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginTextureMode(target)  // Enable drawing to texture
        ClearBackground(.rayWhite)  // Clear texture background

        BeginMode3D(camera)  // Begin 3d mode drawing
            DrawModel(model, position, 0.1, .white)  // Draw 3d model with texture
            DrawGrid(10, 1.0)  // Draw a grid
        EndMode3D()  // End 3d mode drawing, returns to orthographic 2d mode
    EndTextureMode()  // End drawing to texture (now we have a texture available for next passes)

    BeginDrawing()
        ClearBackground(.rayWhite)  // Clear screen background

        // Render generated texture using selected postprocessing shader
        BeginShaderMode(shaders[currentShader])
            // NOTE: Render texture must be y-flipped due to default OpenGL coordinates (left-bottom)
            DrawTextureRec(target.texture, Rectangle(x: 0, y: 0, width: Float(target.texture.width), height: Float(-target.texture.height)), Vector2(x: 0, y: 0), .white)
        EndShaderMode()

        // Draw 2d shapes and text over drawn texture
        DrawRectangle(0, 9, 580, 30, Fade(.lightGray, 0.7))

        DrawText("(c) Church 3D model by Alberto Cano", screenWidth - 200, screenHeight - 20, 10, .gray)
        DrawText("CURRENT POSTPRO SHADER:", 10, 15, 20, .black)
        DrawText(postproShaderText[currentShader], 330, 15, 20, .red)
        DrawText("< >", 540, 10, 30, .darkBlue)
        DrawFPS(700, 15)
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
// Unload all postpro shaders
for i in 0..<MAX_POSTPRO_SHADERS { UnloadShader(shaders[i]) }

UnloadTexture(texture)  // Unload texture
UnloadModel(model)  // Unload model
UnloadRenderTexture(target)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
