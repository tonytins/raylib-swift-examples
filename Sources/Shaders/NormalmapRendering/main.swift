/*******************************************************************************************
*
*   raylib [shaders] example - normalmap rendering
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*        OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Jeremy Montgomery (@Sir_Irk) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Jeremy Montgomery (@Sir_Irk) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_normalmap_rendering.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shaders are included; its two textures are unloaded.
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

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - normalmap rendering")

var camera = Camera()
camera.position = Vector3(x: 0.0, y: 2.0, z: -4.0)
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 45.0
camera.projection = .perspective

// Load basic normal map lighting shader
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/normalmap.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/normalmap.fs"))

// Get some required shader locations
shader.locs[Int(ShaderLocationIndex.mapNormal.rawValue)] = Int32(GetShaderLocation(shader, "normalMap"))
shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shader, "viewPos"))

// NOTE: "matModel" location name is automatically assigned on shader loading,
// no need to get the location again if using that uniform name
// shader.locs[SHADER_LOC_MATRIX_MODEL] = GetShaderLocation(shader, "matModel");

// This example uses just 1 point light
var lightPosition = Vector3(x: 0.0, y: 1.0, z: 0.0)
let lightPosLoc: Int = GetShaderLocation(shader, "lightPos")

// Load a plane model that has proper normals and tangents
var plane: Model = LoadModel(resourcePath("models/plane.glb"))

// Set the plane model's shader and texture maps
plane.materials[0].shader = shader
plane.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = LoadTexture(resourcePath("tiles_diffuse.png"))
plane.materials[0].maps[Int(MaterialMapIndex.normal.rawValue)].texture = LoadTexture(resourcePath("tiles_normal.png"))

// Generate Mipmaps and use TRILINEAR filtering to help with texture aliasing
GenTextureMipmaps(&plane.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture)
GenTextureMipmaps(&plane.materials[0].maps[Int(MaterialMapIndex.normal.rawValue)].texture)

SetTextureFilter(plane.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture, .trilinear)
SetTextureFilter(plane.materials[0].maps[Int(MaterialMapIndex.normal.rawValue)].texture, .trilinear)

// Specular exponent AKA shininess of the material
var specularExponent: Float = 8.0
let specularExponentLoc: Int = GetShaderLocation(shader, "specularExponent")

// Allow toggling the normal map on and off for comparison purposes
var useNormalMap = true
let useNormalMapLoc: Int = GetShaderLocation(shader, "useNormalMap")

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Move the light around on the X and Z axis using WASD keys
    var direction = Vector3()
    if IsKeyDown(.w) { direction = Vector3Add(direction, Vector3(x: 0.0, y: 0.0, z: 1.0)) }
    if IsKeyDown(.s) { direction = Vector3Add(direction, Vector3(x: 0.0, y: 0.0, z: -1.0)) }
    if IsKeyDown(.d) { direction = Vector3Add(direction, Vector3(x: -1.0, y: 0.0, z: 0.0)) }
    if IsKeyDown(.a) { direction = Vector3Add(direction, Vector3(x: 1.0, y: 0.0, z: 0.0)) }

    direction = Vector3Normalize(direction)
    lightPosition = Vector3Add(lightPosition, Vector3Scale(direction, GetFrameTime()*3.0))

    // Increase/Decrease the specular exponent(shininess)
    if IsKeyDown(.up) { specularExponent = Clamp(specularExponent + 40.0*GetFrameTime(), 2.0, 128.0) }
    if IsKeyDown(.down) { specularExponent = Clamp(specularExponent - 40.0*GetFrameTime(), 2.0, 128.0) }

    // Toggle normal map on and off
    if IsKeyPressed(.n) { useNormalMap = !useNormalMap }

    // Spin plane model at a constant rate
    plane.transform = MatrixRotateY(Float(GetTime())*0.5)

    // Update shader values
    let lightPos: [Float] = [lightPosition.x, lightPosition.y, lightPosition.z]
    SetShaderValue(shader, lightPosLoc, lightPos, .vec3)

    let camPos: [Float] = [camera.position.x, camera.position.y, camera.position.z]
    SetShaderValue(shader, Int(shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)]), camPos, .vec3)

    SetShaderValue(shader, specularExponentLoc, &specularExponent, .float)

    // C keeps useNormalMap as an int, 0 or 1, and sends it as is; this sends a whole Int32
    var useNormalMapValue: Int32 = useNormalMap ? 1 : 0
    SetShaderValue(shader, useNormalMapLoc, &useNormalMapValue, .int)
    //--------------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            BeginShaderMode(shader)

                DrawModel(plane, Vector3Zero(), 2.0, .white)

            EndShaderMode()

            // Draw sphere to show light position
            DrawSphereWires(lightPosition, 0.2, 8, 8, .orange)

        EndMode3D()

        let textColor: Color = useNormalMap ? Color.darkGreen : Color.red
        let toggleStr: String = useNormalMap ? "On" : "Off"
        DrawText("Use key [N] to toggle normal map: \(toggleStr)", 10, 10, 10, textColor)

        let yOffset = 24
        DrawText("Use keys [W][A][S][D] to move the light", 10, 10 + yOffset*1, 10, .black)
        DrawText("Use keys [Up][Down] to change specular exponent", 10, 10 + yOffset*2, 10, .black)
        DrawText(TextFormat("Specular Exponent: %.2f", specularExponent), 10, 10 + yOffset*3, 10, .blue)

        DrawFPS(screenWidth - 90, 10)

    EndDrawing()
    //--------------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)
// C leaves the plane's two textures loaded; UnloadModel() doesn't unload textures
UnloadTexture(plane.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture)
UnloadTexture(plane.materials[0].maps[Int(MaterialMapIndex.normal.rawValue)].texture)
UnloadModel(plane)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
