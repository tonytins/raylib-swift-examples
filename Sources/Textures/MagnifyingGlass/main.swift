/*******************************************************************************************
*
*   raylib textures example - magnifying glass
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 5.6, last time updated with raylib 5.6
*
*   Example contributed by Luke Vaughan (@badram) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2026 Luke Vaughan (@badram)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_magnifying_glass.c.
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

InitWindow(screenWidth, screenHeight, "raylib [textures] example - magnifying glass")

let bunny: Texture2D = LoadTexture(resourcePath("raybunny.png"))
let parrots: Texture2D = LoadTexture(resourcePath("parrots.png"))

// Use image draw to generate a mask texture instead of loading it from a file.
var circle: Image = GenImageColor(256, 256, .blank)
ImageDrawCircle(&circle, 128, 128, 128, .white)
let mask: Texture2D = LoadTextureFromImage(circle)  // Copy the mask image from RAM to VRAM
UnloadImage(circle)  // Unload the image from RAM

let magnifiedWorld: RenderTexture2D = LoadRenderTexture(256, 256)

var camera = Camera2D()
// Set magnifying glass zoom
camera.zoom = 2
// Offset by half the size of the magnifying glass to counteract drawing the texture centered on the mouse position
camera.offset = Vector2(x: 128, y: 128)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let mPos: Vector2 = GetMousePosition()
    camera.target = mPos

    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw the normal version of the world
        DrawTexture(parrots, 144, 33, .white)
        DrawText("Use the magnifying glass to find hidden bunnies!", 154, 6, 20, .black)

        // Render to a the magnifying glass
        BeginTextureMode(magnifiedWorld)
            ClearBackground(.rayWhite)

            BeginMode2D(camera)
                // Draw the same things in the magnified world as were in the normal version
                DrawTexture(parrots, 144, 33, .white)
                DrawText("Use the magnifying glass to find hidden bunnies!", 154, 6, 20, .black)

                // Draw bunnies only in the magnified world.
                // BLEND_MULTIPLIED lets them take on the color of the image below them.
                BeginBlendMode(.multiplied)
                    DrawTexture(bunny, 250, 350, .white)
                    DrawTexture(bunny, 500, 100, .white)
                    DrawTexture(bunny, 420, 300, .white)
                    DrawTexture(bunny, 650, 10, .white)
                EndBlendMode()
            EndMode2D()

            // Mask the magnifying glass view texture to a circle
            // To make the mask affect only alpha, a CUSTOM blend mode is used with SEPARATE color/alpha functions
            BeginBlendMode(.customSeparate)
                // C: Color, A: Alpha, s: source (texture to draw), d: destination (texture drawn to)
                //   glSrcRGB: RL_ZERO      - Cs * 0 = 0  - discard source rgb because we don't want to draw our texture's colors at all
                //   glDstRGB: RL_ONE       - Cd * 1 = Cd - use destination colors unmodified
                //   glSrcAlpha: RL_ONE     - As * 1 = As - use source alpha unmodified
                //   glDstAlpha: RL_ZERO    - Ad * 0 = 0  - discard destination alpha
                //   glEqRGB: RL_FUNC_ADD   - Cs(0) + Cd = Cd - destination color is unmodified
                //   glEqAlpha: RL_FUNC_ADD - As + Ad(0) = As - destination alpha is set to source alpha
                rlSetBlendFactorsSeparate(RL_ZERO, RL_ONE, RL_ONE, RL_ZERO, RL_FUNC_ADD, RL_FUNC_ADD)
                DrawTexture(mask, 0, 0, .white)
            EndBlendMode()
        EndTextureMode()

        // Draw magnifiedWorld to screen, centered on cursor
        DrawTextureRec(magnifiedWorld.texture, Rectangle(x: 0, y: 0, width: 256, height: -256), Vector2(x: mPos.x - 128, y: mPos.y - 128), .white)

        // Draw the outer ring of the magnifying glass
        DrawRing(mPos, 126, 130, 0, 360, 64, .black)

        // Draw floating specular highlight on the glass
        let rx: Float = mPos.x/800
        let ry: Float = mPos.y/800
        DrawCircle(Int(mPos.x - 64*rx) - 32, Int(mPos.y - 64*ry) - 32, 4, ColorAlpha(.white, 0.5))

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(parrots)
UnloadTexture(bunny)
UnloadTexture(mask)
UnloadRenderTexture(magnifiedWorld)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
