/*******************************************************************************************
*
*   raylib [models] example - first person maze
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_first_person_maze.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/models folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
// A material's maps are a C array, indexed by the enum's raw value
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - first person maze")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 0.2, y: 0.4, z: 0.2)  // Camera position
camera.target = Vector3(x: 0.185, y: 0.4, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

let imMap: Image = LoadImage(resourcePath("cubicmap.png"))  // Load cubicmap image (RAM)
let cubicmap: Texture2D = LoadTextureFromImage(imMap)  // Convert image to texture to display (VRAM)
let mesh: Mesh = GenMeshCubicmap(imMap, Vector3(x: 1.0, y: 1.0, z: 1.0))
let model: Model = LoadModelFromMesh(mesh)

// NOTE: By default each cube is mapped to one part of texture atlas
let texture: Texture2D = LoadTexture(resourcePath("cubicmap_atlas.png"))  // Load map texture
model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set map diffuse texture

// Get map image data to be used for collision detection
guard let mapPixels = LoadImageColors(imMap) else { fatalError("Couldn't read the cubicmap's pixels") }
UnloadImage(imMap)  // Unload image from RAM

// The cubicmap's size as Ints, for indexing and drawing; texture sizes are Int32
let mapWidth = Int(cubicmap.width), mapHeight = Int(cubicmap.height)

let mapPosition = Vector3(x: -16.0, y: 0.0, z: -8.0)  // Set model position

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let oldCamPos: Vector3 = camera.position  // Store old camera position

    UpdateCamera(&camera, .firstPerson)

    // Check player collision (we simplify to 2D collision detection)
    let playerPos = Vector2(x: camera.position.x, y: camera.position.z)
    let playerRadius: Float = 0.1  // Collision radius (player is modelled as a cilinder for collision)

    var playerCellX: Int = Int(playerPos.x - mapPosition.x + 0.5)
    var playerCellY: Int = Int(playerPos.y - mapPosition.z + 0.5)

    // Out-of-limits security check
    if playerCellX < 0 { playerCellX = 0 }
    else if playerCellX >= mapWidth { playerCellX = mapWidth - 1 }

    if playerCellY < 0 { playerCellY = 0 }
    else if playerCellY >= mapHeight { playerCellY = mapHeight - 1 }

    // Check map collisions using image data and player position against surrounding cells only
    for y in playerCellY - 1...playerCellY + 1 {
        // Avoid map accessing out of bounds
        if (y >= 0) && (y < mapHeight) {
            for x in playerCellX - 1...playerCellX + 1 {
                // NOTE: Collision: Only checking R channel for white pixel
                if ((x >= 0) && (x < mapWidth)) && (mapPixels[y*mapWidth + x].r == 255) && (CheckCollisionCircleRec(playerPos, playerRadius, Rectangle(x: mapPosition.x - 0.5 + Float(x)*1.0, y: mapPosition.z - 0.5 + Float(y)*1.0, width: 1.0, height: 1.0))) {
                    // Collision detected, reset camera position
                    camera.position = oldCamPos
                }
            }
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)
            DrawModel(model, mapPosition, 1.0, .white)  // Draw maze map
        EndMode3D()

        DrawTextureEx(cubicmap, Vector2(x: Float(GetScreenWidth() - mapWidth*4 - 20), y: 20.0), 0.0, 4.0, .white)
        DrawRectangleLines(GetScreenWidth() - mapWidth*4 - 20, 20, mapWidth*4, mapHeight*4, .green)

        // Draw player position radar
        DrawRectangle(GetScreenWidth() - mapWidth*4 - 20 + playerCellX*4, 20 + playerCellY*4, 4, 4, .red)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadImageColors(mapPixels)  // Unload color array

UnloadTexture(cubicmap)  // Unload cubicmap texture
UnloadTexture(texture)  // Unload map texture
UnloadModel(model)  // Unload map model

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
