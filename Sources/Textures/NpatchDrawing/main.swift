/*******************************************************************************************
*
*   raylib [textures] example - npatch drawing
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: Images are loaded in CPU memory (RAM); textures are loaded in GPU memory (VRAM)
*
*   Example originally created with raylib 2.0, last time updated with raylib 2.5
*
*   Example contributed by Jorge A. Gomes (@overdev) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2018-2025 Jorge A. Gomes (@overdev) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_npatch_drawing.c.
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

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - npatch drawing")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)
var nPatchTexture: Texture2D = LoadTexture(resourcePath("ninepatch_button.png"))

var mousePosition = Vector2()
var origin = Vector2(x: 0.0, y: 0.0)

// Position and size of the n-patches
var dstRec1 = Rectangle(x: 480.0, y: 160.0, width: 32.0, height: 32.0)
var dstRec2 = Rectangle(x: 160.0, y: 160.0, width: 32.0, height: 32.0)
var dstRecH = Rectangle(x: 160.0, y: 93.0, width: 32.0, height: 32.0)
var dstRecV = Rectangle(x: 92.0, y: 160.0, width: 32.0, height: 32.0)

// A 9-patch (NPATCH_NINE_PATCH) changes its sizes in both axis
var ninePatchInfo1 = NPatchInfo(source: Rectangle(x: 0.0, y: 0.0, width: 64.0, height: 64.0), left: 12, top: 40, right: 12, bottom: 12, layout: .ninePatch)
var ninePatchInfo2 = NPatchInfo(source: Rectangle(x: 0.0, y: 128.0, width: 64.0, height: 64.0), left: 16, top: 16, right: 16, bottom: 16, layout: .ninePatch)

// A horizontal 3-patch (NPATCH_THREE_PATCH_HORIZONTAL) changes its sizes along the x axis only
var h3PatchInfo = NPatchInfo(source: Rectangle(x: 0.0, y: 64.0, width: 64.0, height: 64.0), left: 8, top: 8, right: 8, bottom: 8, layout: .threePatchHorizontal)

// A vertical 3-patch (NPATCH_THREE_PATCH_VERTICAL) changes its sizes along the y axis only
var v3PatchInfo = NPatchInfo(source: Rectangle(x: 0.0, y: 192.0, width: 64.0, height: 64.0), left: 6, top: 6, right: 6, bottom: 6, layout: .threePatchVertical)

SetTargetFPS(60)
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    mousePosition = GetMousePosition()

    // Resize the n-patches based on mouse position
    dstRec1.width = mousePosition.x - dstRec1.x
    dstRec1.height = mousePosition.y - dstRec1.y
    dstRec2.width = mousePosition.x - dstRec2.x
    dstRec2.height = mousePosition.y - dstRec2.y
    dstRecH.width = mousePosition.x - dstRecH.x
    dstRecV.height = mousePosition.y - dstRecV.y

    // Set a minimum width and/or height
    if dstRec1.width < 1.0 { dstRec1.width = 1.0 }
    if dstRec1.width > 300.0 { dstRec1.width = 300.0 }
    if dstRec1.height < 1.0 { dstRec1.height = 1.0 }
    if dstRec2.width < 1.0 { dstRec2.width = 1.0 }
    if dstRec2.width > 300.0 { dstRec2.width = 300.0 }
    if dstRec2.height < 1.0 { dstRec2.height = 1.0 }
    if dstRecH.width < 1.0 { dstRecH.width = 1.0 }
    if dstRecV.height < 1.0 { dstRecV.height = 1.0 }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw the n-patches
        DrawTextureNPatch(nPatchTexture, ninePatchInfo2, dstRec2, origin, 0.0, .white)
        DrawTextureNPatch(nPatchTexture, ninePatchInfo1, dstRec1, origin, 0.0, .white)
        DrawTextureNPatch(nPatchTexture, h3PatchInfo, dstRecH, origin, 0.0, .white)
        DrawTextureNPatch(nPatchTexture, v3PatchInfo, dstRecV, origin, 0.0, .white)

        // Draw the source texture
        DrawRectangleLines(5, 88, 74, 266, .blue)
        DrawTexture(nPatchTexture, 10, 93, .white)
        DrawText("TEXTURE", 15, 360, 10, .darkGray)

        DrawText("Move the mouse to stretch or shrink the n-patches", 10, 20, 20, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(nPatchTexture)  // Texture unloading

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
