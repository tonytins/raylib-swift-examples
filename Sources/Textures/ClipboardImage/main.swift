/*******************************************************************************************
*
*   raylib [textures] example - clipboard image
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Maicon Santana (@maiconpintoabreu) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2026 Maicon Santana (@maiconpintoabreu)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_clipboard_image.c.
*   Altered from the original: translated from C to Swift; textures are unloaded only for the
*   slots in use.
*
********************************************************************************************/

import Raylib

let MAX_TEXTURE_COLLECTION = 20

struct TextureCollection {
    var texture: Texture2D = Texture2D()
    var position: Vector2 = Vector2()
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - clipboard image")

var collection = Array(repeating: TextureCollection(), count: MAX_TEXTURE_COLLECTION)
var currentCollectionIndex = 0

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.r) {  // Reset image collection
        // Unload textures to avoid memory leaks
        // C unloads all MAX_TEXTURE_COLLECTION slots without clearing them, so a later reset
        // unloads the same ids again; this unloads only the slots in use
        for i in 0..<currentCollectionIndex { UnloadTexture(collection[i].texture) }

        currentCollectionIndex = 0
    }

    if IsKeyDown(.leftControl) && IsKeyPressed(.v) && (currentCollectionIndex < MAX_TEXTURE_COLLECTION) {
        let image: Image = GetClipboardImage()

        if IsImageValid(image) {
            collection[currentCollectionIndex].texture = LoadTextureFromImage(image)
            collection[currentCollectionIndex].position = GetMousePosition()
            currentCollectionIndex += 1
            UnloadImage(image)
        } else { print("INFO: IMAGE: Could not retrieve image from clipboard") }  // C's TraceLog() can't be called from Swift
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        for i in 0..<currentCollectionIndex {
            if IsTextureValid(collection[i].texture) {
                let width = Float(collection[i].texture.width), height = Float(collection[i].texture.height)
                DrawTexturePro(collection[i].texture, Rectangle(x: 0, y: 0, width: width, height: height), Rectangle(x: collection[i].position.x, y: collection[i].position.y, width: width, height: height), Vector2(x: width*0.5, y: height*0.5), 0.0, .white)
            }
        }

        DrawRectangle(0, 0, screenWidth, 40, .black)
        DrawText("Clipboard Image - Ctrl+V to Paste and R to Reset ", 120, 10, 20, .lightGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
for i in 0..<currentCollectionIndex {
    UnloadTexture(collection[i].texture)
}

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
