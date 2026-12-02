/*******************************************************************************************
*
*   raylib [textures] example - image processing
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: Images are loaded in CPU memory (RAM); textures are loaded in GPU memory (VRAM)
*
*   Example originally created with raylib 1.4, last time updated with raylib 3.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2016-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_image_processing.c.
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

let NUM_PROCESSES = 9

// The toggles are walked by number, so currentProcess stays an Int and the switch reads it
// back as an ImageProcess
enum ImageProcess: Int {
    case none = 0
    case colorGrayscale
    case colorTint
    case colorInvert
    case colorContrast
    case colorBrightness
    case gaussianBlur
    case flipVertical
    case flipHorizontal
}

let processText: [String] = ["NO PROCESSING", "COLOR GRAYSCALE", "COLOR TINT", "COLOR INVERT", "COLOR CONTRAST", "COLOR BRIGHTNESS", "GAUSSIAN BLUR", "FLIP VERTICAL", "FLIP HORIZONTAL"]

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - image processing")

// NOTE: Textures MUST be loaded after Window initialization (OpenGL context is required)

var imOrigin: Image = LoadImage(resourcePath("parrots.png"))  // Loaded in CPU memory (RAM)
ImageFormat(&imOrigin, .uncompressedR8g8b8a8)  // Format image to RGBA 32bit (required for texture update) <-- ISSUE
var texture: Texture2D = LoadTextureFromImage(imOrigin)  // Image converted to texture, GPU memory (VRAM)

var imCopy: Image = ImageCopy(imOrigin)

var currentProcess = ImageProcess.none.rawValue
var textureReload = false

var toggleRecs = Array(repeating: Rectangle(), count: NUM_PROCESSES)
var mouseHoverRec = -1

for i in 0..<NUM_PROCESSES { toggleRecs[i] = Rectangle(x: 40.0, y: Float(50 + 32*i), width: 150.0, height: 30.0) }

SetTargetFPS(60)
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------

    // Mouse toggle group logic
    for i in 0..<NUM_PROCESSES {
        if CheckCollisionPointRec(GetMousePosition(), toggleRecs[i]) {
            mouseHoverRec = i

            if IsMouseButtonReleased(.left) {
                currentProcess = i
                textureReload = true
            }
            break
        } else { mouseHoverRec = -1 }
    }

    // Keyboard toggle group logic
    if IsKeyPressed(.down) {
        currentProcess += 1
        if currentProcess > (NUM_PROCESSES - 1) { currentProcess = 0 }
        textureReload = true
    } else if IsKeyPressed(.up) {
        currentProcess -= 1
        if currentProcess < 0 { currentProcess = 7 }  // C wraps to 7 (FLIP VERTICAL), not the last process
        textureReload = true
    }

    // Reload texture when required
    if textureReload {
        UnloadImage(imCopy)  // Unload image-copy data
        imCopy = ImageCopy(imOrigin)  // Restore image-copy from image-origin

        // NOTE: Image processing is a costly CPU process to be done every frame,
        // If image processing is required in a frame-basis, it should be done
        // with a texture and by shaders
        switch ImageProcess(rawValue: currentProcess)! {  // Always 0 to NUM_PROCESSES - 1
            case .colorGrayscale: ImageColorGrayscale(&imCopy)
            case .colorTint: ImageColorTint(&imCopy, .green)
            case .colorInvert: ImageColorInvert(&imCopy)
            case .colorContrast: ImageColorContrast(&imCopy, -40)
            case .colorBrightness: ImageColorBrightness(&imCopy, -80)
            case .gaussianBlur: ImageBlurGaussian(&imCopy, 10)
            case .flipVertical: ImageFlipVertical(&imCopy)
            case .flipHorizontal: ImageFlipHorizontal(&imCopy)
            case .none: break
        }

        if let pixels = LoadImageColors(imCopy) {  // Load pixel data from image (RGBA 32bit)
            UpdateTexture(texture, pixels)  // Update texture with new image data
            UnloadImageColors(pixels)  // Unload pixels data from RAM
        }

        textureReload = false
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("IMAGE PROCESSING:", 40, 30, 10, .darkGray)

        // Draw rectangles
        for i in 0..<NUM_PROCESSES {
            DrawRectangleRec(toggleRecs[i], ((i == currentProcess) || (i == mouseHoverRec)) ? Color.skyBlue : Color.lightGray)
            DrawRectangleLines(Int(toggleRecs[i].x), Int(toggleRecs[i].y), Int(toggleRecs[i].width), Int(toggleRecs[i].height), ((i == currentProcess) || (i == mouseHoverRec)) ? Color.blue : Color.gray)
            DrawText( processText[i], Int( toggleRecs[i].x + toggleRecs[i].width/2 - Float(MeasureText(processText[i], 10))/2), Int(toggleRecs[i].y) + 11, 10, ((i == currentProcess) || (i == mouseHoverRec)) ? Color.darkBlue : Color.darkGray)
        }

        DrawTexture(texture, screenWidth - Int(texture.width) - 60, screenHeight/2 - Int(texture.height)/2, .white)
        DrawRectangleLines(screenWidth - Int(texture.width) - 60, screenHeight/2 - Int(texture.height)/2, Int(texture.width), Int(texture.height), .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Unload texture from VRAM
UnloadImage(imOrigin)  // Unload image-origin from RAM
UnloadImage(imCopy)  // Unload image-copy from RAM

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
