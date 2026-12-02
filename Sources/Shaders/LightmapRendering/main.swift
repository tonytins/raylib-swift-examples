/*******************************************************************************************
*
*   raylib [shaders] example - lightmap rendering
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3)
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by Jussi Viitala (@nullstare) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Jussi Viitala (@nullstare) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_lightmap_rendering.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shaders are included; the lightmap render texture is unloaded.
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

let MAP_SIZE = 16

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)  // Enable Multi Sampling Anti Aliasing 4x (if available)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - lightmap rendering")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 4.0, y: 6.0, z: 8.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

var mesh: Mesh = GenMeshPlane(Float(MAP_SIZE), Float(MAP_SIZE), 1, 1)

// GenMeshPlane doesn't generate texcoords2 so we will upload them separately
// raylib frees mesh data itself in UnloadMesh(), so it comes from MemAlloc(), not a Swift array
let texcoords2Size = Int(mesh.vertexCount)*2*MemoryLayout<Float>.stride
guard let texcoords2 = MemAlloc(texcoords2Size) else { fatalError("MemAlloc failed") }
mesh.texcoords2 = texcoords2.bindMemory(to: Float.self, capacity: Int(mesh.vertexCount)*2)

// X                          // Y
mesh.texcoords2[0] = 0.0;    mesh.texcoords2[1] = 0.0
mesh.texcoords2[2] = 1.0;    mesh.texcoords2[3] = 0.0
mesh.texcoords2[4] = 0.0;    mesh.texcoords2[5] = 1.0
mesh.texcoords2[6] = 1.0;    mesh.texcoords2[7] = 1.0

// Load a new texcoords2 attributes buffer
mesh.vboId[Int(ShaderLocationIndex.vertexTexcoord02.rawValue)] = rlLoadVertexBuffer(mesh.texcoords2, Int32(texcoords2Size), false)
rlEnableVertexArray(mesh.vaoId)

// Index 5 is for texcoords2
rlSetVertexAttribute(5, 2, RL_FLOAT, false, 0, 0)
rlEnableVertexAttribute(5)
rlDisableVertexArray()

// Load lightmap shader
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/lightmap.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/lightmap.fs"))

var texture: Texture = LoadTexture(resourcePath("cubicmap_atlas.png"))
let light: Texture = LoadTexture(resourcePath("spark_flame.png"))

GenTextureMipmaps(&texture)
SetTextureFilter(texture, .trilinear)

var lightmap: RenderTexture = LoadRenderTexture(MAP_SIZE, MAP_SIZE)

var material: Material = LoadMaterialDefault()
material.shader = shader
material.maps[Int(MaterialMapIndex.albedo.rawValue)].texture = texture
material.maps[Int(MaterialMapIndex.metalness.rawValue)].texture = lightmap.texture

// Drawing to lightmap
BeginTextureMode(lightmap)
    ClearBackground(.black)

    BeginBlendMode(.additive)
        DrawTexturePro(light, Rectangle(x: 0, y: 0, width: Float(light.width), height: Float(light.height)), Rectangle(x: 0, y: 0, width: 2.0*Float(MAP_SIZE), height: 2.0*Float(MAP_SIZE)), Vector2(x: Float(MAP_SIZE), y: Float(MAP_SIZE)), 0.0, .red)
        DrawTexturePro(light, Rectangle(x: 0, y: 0, width: Float(light.width), height: Float(light.height)), Rectangle(x: Float(MAP_SIZE)*0.8, y: Float(MAP_SIZE)/2.0, width: 2.0*Float(MAP_SIZE), height: 2.0*Float(MAP_SIZE)), Vector2(x: Float(MAP_SIZE), y: Float(MAP_SIZE)), 0.0, .blue)
        DrawTexturePro(light, Rectangle(x: 0, y: 0, width: Float(light.width), height: Float(light.height)), Rectangle(x: Float(MAP_SIZE)*0.8, y: Float(MAP_SIZE)*0.8, width: Float(MAP_SIZE), height: Float(MAP_SIZE)), Vector2(x: Float(MAP_SIZE)/2.0, y: Float(MAP_SIZE)/2.0), 0.0, .green)
    BeginBlendMode(.alpha)
EndTextureMode()

// NOTE: To enable trilinear filtering we need mipmaps available for texture
GenTextureMipmaps(&lightmap.texture)
SetTextureFilter(lightmap.texture, .trilinear)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)
            DrawMesh(mesh, material, MatrixIdentity())
        EndMode3D()

        DrawTexturePro(lightmap.texture, Rectangle(x: 0, y: 0, width: -Float(MAP_SIZE), height: -Float(MAP_SIZE)), Rectangle(x: Float(GetRenderWidth()) - Float(MAP_SIZE)*8 - 10, y: 10, width: Float(MAP_SIZE)*8, height: Float(MAP_SIZE)*8), Vector2(x: 0.0, y: 0.0), 0.0, .white)

        DrawText("LIGHTMAP: \(MAP_SIZE)x\(MAP_SIZE) pixels", GetRenderWidth() - 130, 20 + MAP_SIZE*8, 10, .green)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadMesh(mesh)  // Unload the mesh
UnloadShader(shader)  // Unload shader
UnloadTexture(texture)  // Unload texture
UnloadTexture(light)  // Unload texture
UnloadRenderTexture(lightmap)  // C leaves the lightmap loaded

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
