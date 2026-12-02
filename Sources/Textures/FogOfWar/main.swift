/*******************************************************************************************
*
*   raylib [textures] example - fog of war
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 4.2, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2018-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_fog_of_war.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAP_TILE_SIZE = 32  // Tiles size 32x32 pixels
let PLAYER_SIZE = 16  // Player size
let PLAYER_TILE_VISIBILITY = 2  // Player can see 2 tiles around its position

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Map data type
// C allocates the two tile buffers with calloc() and frees them at the end; Swift arrays
// hold the same bytes and free themselves
struct Map {
    var tilesX = 0  // Number of tiles in X axis
    var tilesY = 0  // Number of tiles in Y axis
    var tileIds: [UInt8] = []  // Tile ids (tilesX*tilesY), defines type of tile to draw
    var tileFog: [UInt8] = []  // Tile fog state (tilesX*tilesY), defines if a tile has fog or half-fog
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - fog of war")

var map = Map()
map.tilesX = 25
map.tilesY = 15

// NOTE: We can have up to 256 values for tile ids and for tile fog state,
// probably we don't need that many values for fog state, it can be optimized
// to use only 2 bits per fog state (reducing size by 4) but logic will be a bit more complex
map.tileIds = Array(repeating: 0, count: map.tilesX*map.tilesY)
map.tileFog = Array(repeating: 0, count: map.tilesX*map.tilesY)

// Load map tiles (generating 2 random tile ids for testing)
// NOTE: Map tile ids should be probably loaded from an external map file
for i in 0..<map.tilesY*map.tilesX { map.tileIds[i] = UInt8(GetRandomValue(0, 1)) }

// Player position on the screen (pixel coordinates, not tile coordinates)
var playerPosition = Vector2(x: 180, y: 130)
var playerTileX = 0
var playerTileY = 0

// Render texture to render fog of war
// NOTE: To get an automatic smooth-fog effect we use a render texture to render fog
// at a smaller size (one pixel per tile) and scale it on drawing with bilinear filtering
let fogOfWar: RenderTexture2D = LoadRenderTexture(map.tilesX, map.tilesY)
SetTextureFilter(fogOfWar.texture, .bilinear)
SetTextureWrap(fogOfWar.texture, .clamp)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Move player around
    if IsKeyDown(.right) { playerPosition.x += 5 }
    if IsKeyDown(.left) { playerPosition.x -= 5 }
    if IsKeyDown(.down) { playerPosition.y += 5 }
    if IsKeyDown(.up) { playerPosition.y -= 5 }

    // Check player position to avoid moving outside tilemap limits
    let mapWidth = Float(map.tilesX*MAP_TILE_SIZE), mapHeight = Float(map.tilesY*MAP_TILE_SIZE)
    if playerPosition.x < 0 { playerPosition.x = 0 }
    else if (playerPosition.x + Float(PLAYER_SIZE)) > mapWidth { playerPosition.x = mapWidth - Float(PLAYER_SIZE) }
    if playerPosition.y < 0 { playerPosition.y = 0 }
    else if (playerPosition.y + Float(PLAYER_SIZE)) > mapHeight { playerPosition.y = mapHeight - Float(PLAYER_SIZE) }

    // Previous visited tiles are set to partial fog
    for i in 0..<map.tilesX*map.tilesY where map.tileFog[i] == 1 { map.tileFog[i] = 2 }

    // Get current tile position from player pixel position
    playerTileX = Int((playerPosition.x + Float(MAP_TILE_SIZE)/2)/Float(MAP_TILE_SIZE))
    playerTileY = Int((playerPosition.y + Float(MAP_TILE_SIZE)/2)/Float(MAP_TILE_SIZE))

    // Check visibility and update fog
    // NOTE: We check tilemap limits to avoid processing tiles out-of-array-bounds (it could crash program)
    for y in (playerTileY - PLAYER_TILE_VISIBILITY)..<(playerTileY + PLAYER_TILE_VISIBILITY) {
        for x in (playerTileX - PLAYER_TILE_VISIBILITY)..<(playerTileX + PLAYER_TILE_VISIBILITY) {
            if (x >= 0) && (x < map.tilesX) && (y >= 0) && (y < map.tilesY) { map.tileFog[y*map.tilesX + x] = 1 }
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // Draw fog of war to a small render texture for automatic smoothing on scaling
    BeginTextureMode(fogOfWar)
        ClearBackground(.blank)
        for y in 0..<map.tilesY {
            for x in 0..<map.tilesX {
                if map.tileFog[y*map.tilesX + x] == 0 { DrawRectangle(x, y, 1, 1, .black) }
                else if map.tileFog[y*map.tilesX + x] == 2 { DrawRectangle(x, y, 1, 1, Fade(.black, 0.8)) }
            }
        }
    EndTextureMode()

    BeginDrawing()

        ClearBackground(.rayWhite)

        for y in 0..<map.tilesY {
            for x in 0..<map.tilesX {
                // Draw tiles from id (and tile borders)
                DrawRectangle(x*MAP_TILE_SIZE, y*MAP_TILE_SIZE, MAP_TILE_SIZE, MAP_TILE_SIZE, (map.tileIds[y*map.tilesX + x] == 0) ? .blue : Fade(.blue, 0.9))
                DrawRectangleLines(x*MAP_TILE_SIZE, y*MAP_TILE_SIZE, MAP_TILE_SIZE, MAP_TILE_SIZE, Fade(.darkBlue, 0.5))
            }
        }

        // Draw player
        DrawRectangleV(playerPosition, Vector2(x: Float(PLAYER_SIZE), y: Float(PLAYER_SIZE)), .red)

        // Draw fog of war (scaled to full map, bilinear filtering)
        DrawTexturePro(fogOfWar.texture, Rectangle(x: 0, y: 0, width: Float(fogOfWar.texture.width), height: -Float(fogOfWar.texture.height)),
                       Rectangle(x: 0, y: 0, width: Float(map.tilesX*MAP_TILE_SIZE), height: Float(map.tilesY*MAP_TILE_SIZE)), Vector2(x: 0, y: 0), 0.0, .white)

        // Draw player current tile
        DrawText("Current tile: [\(playerTileX),\(playerTileY)]", 10, 10, 20, .rayWhite)
        DrawText("ARROW KEYS to move", 10, screenHeight - 25, 20, .rayWhite)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(fogOfWar)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
