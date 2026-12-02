/*******************************************************************************************
*
*   raylib [textures] example - image kernel
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: Images are loaded in CPU memory (RAM); textures are loaded in GPU memory (VRAM)
*
*   Example contributed by Karim Salem (@kimo-s) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example originally created with raylib 1.3, last time updated with raylib 1.3
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Karim Salem (@kimo-s)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_image_kernel.c.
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

//------------------------------------------------------------------------------------
// Module Functions Declaration
//------------------------------------------------------------------------------------

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [textures] example - image kernel")

var image: Image = LoadImage(resourcePath("cat.png"))  // Loaded in CPU memory (RAM)

var gaussiankernel: [Float] = [1.0, 2.0, 1.0, 2.0, 4.0, 2.0, 1.0, 2.0, 1.0]

var sobelkernel: [Float] = [1.0, 0.0, -1.0, 2.0, 0.0, -2.0, 1.0, 0.0, -1.0]

var sharpenkernel: [Float] = [0.0, -1.0, 0.0, -1.0, 5.0, -1.0, 0.0, -1.0, 0.0]

NormalizeKernel(&gaussiankernel, 9)
NormalizeKernel(&sharpenkernel, 9)
NormalizeKernel(&sobelkernel, 9)

var catSharpend: Image = ImageCopy(image)
ImageKernelConvolution(&catSharpend, sharpenkernel, 9)

var catSobel: Image = ImageCopy(image)
ImageKernelConvolution(&catSobel, sobelkernel, 9)

var catGaussian: Image = ImageCopy(image)

for _ in 0..<6 {
    ImageKernelConvolution(&catGaussian, gaussiankernel, 9)
}

ImageCrop(&image, Rectangle(x: 0, y: 0, width: Float(200), height: Float(450)))
ImageCrop(&catGaussian, Rectangle(x: 0, y: 0, width: Float(200), height: Float(450)))
ImageCrop(&catSobel, Rectangle(x: 0, y: 0, width: Float(200), height: Float(450)))
ImageCrop(&catSharpend, Rectangle(x: 0, y: 0, width: Float(200), height: Float(450)))

// Images converted to texture, GPU memory (VRAM)
var texture: Texture2D = LoadTextureFromImage(image)
var catSharpendTexture: Texture2D = LoadTextureFromImage(catSharpend)
var catSobelTexture: Texture2D = LoadTextureFromImage(catSobel)
var catGaussianTexture: Texture2D = LoadTextureFromImage(catGaussian)

// Once images have been converted to texture and uploaded to VRAM,
// they can be unloaded from RAM
UnloadImage(image)
UnloadImage(catGaussian)
UnloadImage(catSobel)
UnloadImage(catSharpend)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // TODO: Update your variables here
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTexture(catSharpendTexture, 0, 0, .white)
        DrawTexture(catSobelTexture, 200, 0, .white)
        DrawTexture(catGaussianTexture, 400, 0, .white)
        DrawTexture(texture, 600, 0, .white)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)
UnloadTexture(catGaussianTexture)
UnloadTexture(catSobelTexture)
UnloadTexture(catSharpendTexture)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
// C takes a pointer to the kernel; Swift takes the array inout
func NormalizeKernel(_ kernel: inout [Float], _ size: Int) {
    var sum: Float = 0.0
    for i in 0..<size { sum += kernel[i] }

    if sum != 0.0 {
        for i in 0..<size { kernel[i] /= sum }
    }
}
