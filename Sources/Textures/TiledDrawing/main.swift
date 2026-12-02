/*******************************************************************************************
*
*   raylib [textures] example - tiled drawing
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 3.0, last time updated with raylib 4.2
*
*   Example contributed by Vlad Adrian (@demizdor) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2020-2025 Vlad Adrian (@demizdor) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_tiled_drawing.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/textures folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

let OPT_WIDTH = 220  // Max width for the options container
let MARGIN_SIZE = 8  // Size for the margins
let COLOR_SIZE = 16  // Size of the color select buttons

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.windowResizable)  // Make the window resizable
InitWindow(screenWidth, screenHeight, "raylib [textures] example - tiled drawing")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)
let texPattern: Texture = LoadTexture(resourcePath("patterns.png"))
SetTextureFilter(texPattern, .bilinear)  // Makes the texture smoother when upscaled

// Coordinates for all patterns inside the texture
let recPattern: [Rectangle] = [
    Rectangle(x: 3, y: 3, width: 66, height: 66),
    Rectangle(x: 75, y: 3, width: 100, height: 100),
    Rectangle(x: 3, y: 75, width: 66, height: 66),
    Rectangle(x: 7, y: 156, width: 50, height: 50),
    Rectangle(x: 85, y: 106, width: 90, height: 45),
    Rectangle(x: 75, y: 154, width: 100, height: 60),
]

// Setup colors
let colors: [Color] = [.black, .maroon, .orange, .blue, .purple, .beige, .lime, .red, .darkGray, .skyBlue]
let MAX_COLORS = colors.count
var colorRec = Array(repeating: Rectangle(), count: MAX_COLORS)

// Calculate rectangle for each color
var x = 0, y = 0
for i in 0..<MAX_COLORS {
    colorRec[i].x = 2.0 + Float(MARGIN_SIZE + x)
    colorRec[i].y = 22.0 + 256.0 + Float(MARGIN_SIZE + y)
    colorRec[i].width = Float(COLOR_SIZE)*2.0
    colorRec[i].height = Float(COLOR_SIZE)

    if i == (MAX_COLORS/2 - 1) {
        x = 0
        y += COLOR_SIZE + MARGIN_SIZE
    } else { x += (COLOR_SIZE*2 + MARGIN_SIZE) }
}

var activePattern = 0, activeCol = 0
var scale: Float = 1.0, rotation: Float = 0.0

SetTargetFPS(60)
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Handle mouse
    if IsMouseButtonPressed(.left) {
        let mouse = GetMousePosition()

        // Check which pattern was clicked and set it as the active pattern
        for i in recPattern.indices {
            if CheckCollisionPointRec(mouse, Rectangle(x: Float(2 + MARGIN_SIZE) + recPattern[i].x, y: Float(40 + MARGIN_SIZE) + recPattern[i].y, width: recPattern[i].width, height: recPattern[i].height)) {
                activePattern = i
                break
            }
        }

        // Check to see which color was clicked and set it as the active color
        for i in 0..<MAX_COLORS {
            if CheckCollisionPointRec(mouse, colorRec[i]) {
                activeCol = i
                break
            }
        }
    }

    // Handle keys: change scale
    if IsKeyPressed(.up) { scale += 0.25 }
    if IsKeyPressed(.down) { scale -= 0.25 }
    if scale > 10.0 { scale = 10.0 }
    else if scale <= 0.0 { scale = 0.25 }

    // Handle keys: change rotation
    if IsKeyPressed(.left) { rotation -= 25.0 }
    if IsKeyPressed(.right) { rotation += 25.0 }

    // Handle keys: reset
    if IsKeyPressed(.space) { rotation = 0.0; scale = 1.0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.rayWhite)

        // Draw the tiled area
        DrawTextureTiled(texPattern, recPattern[activePattern],
            Rectangle(x: Float(OPT_WIDTH + MARGIN_SIZE), y: Float(MARGIN_SIZE), width: Float(GetScreenWidth() - OPT_WIDTH) - 2.0*Float(MARGIN_SIZE), height: Float(GetScreenHeight()) - 2.0*Float(MARGIN_SIZE)),
            Vector2(x: 0.0, y: 0.0), rotation, scale, colors[activeCol])

        // Draw options
        DrawRectangle(MARGIN_SIZE, MARGIN_SIZE, OPT_WIDTH - MARGIN_SIZE, GetScreenHeight() - 2*MARGIN_SIZE, ColorAlpha(.lightGray, 0.5))

        DrawText("Select Pattern", 2 + MARGIN_SIZE, 30 + MARGIN_SIZE, 10, .black)
        DrawTexture(texPattern, 2 + MARGIN_SIZE, 40 + MARGIN_SIZE, .black)
        DrawRectangle(2 + MARGIN_SIZE + Int(recPattern[activePattern].x), 40 + MARGIN_SIZE + Int(recPattern[activePattern].y), Int(recPattern[activePattern].width), Int(recPattern[activePattern].height), ColorAlpha(.darkBlue, 0.3))

        DrawText("Select Color", 2 + MARGIN_SIZE, 10 + 256 + MARGIN_SIZE, 10, .black)
        for i in 0..<MAX_COLORS {
            DrawRectangleRec(colorRec[i], colors[i])
            if activeCol == i { DrawRectangleLinesEx(colorRec[i], 3, ColorAlpha(.white, 0.5)) }
        }

        DrawText("Scale (UP/DOWN to change)", 2 + MARGIN_SIZE, 80 + 256 + MARGIN_SIZE, 10, .black)
        DrawText(TextFormat("%.2fx", scale), 2 + MARGIN_SIZE, 92 + 256 + MARGIN_SIZE, 20, .black)

        DrawText("Rotation (LEFT/RIGHT to change)", 2 + MARGIN_SIZE, 122 + 256 + MARGIN_SIZE, 10, .black)
        DrawText(TextFormat("%.0f degrees", rotation), 2 + MARGIN_SIZE, 134 + 256 + MARGIN_SIZE, 20, .black)

        DrawText("Press [SPACE] to reset", 2 + MARGIN_SIZE, 164 + 256 + MARGIN_SIZE, 10, .darkBlue)

        // Draw FPS
        DrawText("\(GetFPS()) FPS", 2 + MARGIN_SIZE, 2 + MARGIN_SIZE, 20, .black)
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texPattern)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

// Draw part of a texture (defined by a rectangle) with rotation and scale tiled into dest
// C keeps the tile size and offsets as ints; here they're whole-number Floats, which gives
// the same values without converting at every use
func DrawTextureTiled(_ texture: Texture2D, _ source: Rectangle, _ dest: Rectangle, _ origin: Vector2, _ rotation: Float, _ scale: Float, _ tint: Color) {
    if (texture.id <= 0) || (scale <= 0.0) { return }  // Wanna see a infinite loop?!...just delete this line!
    if (source.width == 0) || (source.height == 0) { return }

    let tileWidth = (source.width*scale).rounded(.towardZero), tileHeight = (source.height*scale).rounded(.towardZero)
    if (dest.width < tileWidth) && (dest.height < tileHeight) {
        // Can fit only one tile
        DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: (dest.width/tileWidth)*source.width, height: (dest.height/tileHeight)*source.height),
                       Rectangle(x: dest.x, y: dest.y, width: dest.width, height: dest.height), origin, rotation, tint)
    } else if dest.width <= tileWidth {
        // Tiled vertically (one column)
        var dy: Float = 0
        while dy + tileHeight < dest.height {
            DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: (dest.width/tileWidth)*source.width, height: source.height), Rectangle(x: dest.x, y: dest.y + dy, width: dest.width, height: tileHeight), origin, rotation, tint)
            dy += tileHeight
        }

        // Fit last tile
        if dy < dest.height {
            DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: (dest.width/tileWidth)*source.width, height: ((dest.height - dy)/tileHeight)*source.height),
                           Rectangle(x: dest.x, y: dest.y + dy, width: dest.width, height: dest.height - dy), origin, rotation, tint)
        }
    } else if dest.height <= tileHeight {
        // Tiled horizontally (one row)
        var dx: Float = 0
        while dx + tileWidth < dest.width {
            DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: source.width, height: (dest.height/tileHeight)*source.height), Rectangle(x: dest.x + dx, y: dest.y, width: tileWidth, height: dest.height), origin, rotation, tint)
            dx += tileWidth
        }

        // Fit last tile
        if dx < dest.width {
            DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: ((dest.width - dx)/tileWidth)*source.width, height: (dest.height/tileHeight)*source.height),
                           Rectangle(x: dest.x + dx, y: dest.y, width: dest.width - dx, height: dest.height), origin, rotation, tint)
        }
    } else {
        // Tiled both horizontally and vertically (rows and columns)
        var dx: Float = 0
        while dx + tileWidth < dest.width {
            var dy: Float = 0
            while dy + tileHeight < dest.height {
                DrawTexturePro(texture, source, Rectangle(x: dest.x + dx, y: dest.y + dy, width: tileWidth, height: tileHeight), origin, rotation, tint)
                dy += tileHeight
            }

            if dy < dest.height {
                DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: source.width, height: ((dest.height - dy)/tileHeight)*source.height),
                               Rectangle(x: dest.x + dx, y: dest.y + dy, width: tileWidth, height: dest.height - dy), origin, rotation, tint)
            }
            dx += tileWidth
        }

        // Fit last column of tiles
        if dx < dest.width {
            var dy: Float = 0
            while dy + tileHeight < dest.height {
                DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: ((dest.width - dx)/tileWidth)*source.width, height: source.height),
                               Rectangle(x: dest.x + dx, y: dest.y + dy, width: dest.width - dx, height: tileHeight), origin, rotation, tint)
                dy += tileHeight
            }

            // Draw final tile in the bottom right corner
            if dy < dest.height {
                DrawTexturePro(texture, Rectangle(x: source.x, y: source.y, width: ((dest.width - dx)/tileWidth)*source.width, height: ((dest.height - dy)/tileHeight)*source.height),
                               Rectangle(x: dest.x + dx, y: dest.y + dy, width: dest.width - dx, height: dest.height - dy), origin, rotation, tint)
            }
        }
    }
}
