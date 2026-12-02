/*******************************************************************************************
*
*   raylib [shaders] example - mandelbrot set
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3)
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Jordi Santonja (@JordSant)
*   Based on previous work by Josh Colclough (@joshcol9232)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Jordi Santonja (@JordSant)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_mandelbrot_set.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shaders are included; it uses only the desktop iteration counts.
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

// A few good interesting places
let pointsOfInterest: [[Float]] = [
    [-1.76826775, -0.00422996283, 28435.9238],
    [0.322004497, -0.0357099883, 56499.7266],
    [-0.748880744, -0.0562955774, 9237.59082],
    [-1.78385007, -0.0156200649, 14599.5283],
    [-0.0985441282, -0.924688697, 26259.8535],
    [0.317785531, -0.0322612226, 29297.9258],
]

let screenWidth = 800
let screenHeight = 450
let zoomSpeed: Float = 1.01
let offsetSpeedMul: Float = 2.0

let startingZoom: Float = 0.6
let startingOffset: [Float] = [-0.5, 0.0]

// Initialization
//--------------------------------------------------------------------------------------
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - mandelbrot set")

// Load mandelbrot set shader
// NOTE: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/mandelbrot_set.fs"))

// Create a RenderTexture2D to be used for render to texture
let target: RenderTexture2D = LoadRenderTexture(GetScreenWidth(), GetScreenHeight())

// Offset and zoom to draw the mandelbrot set at. (centered on screen and default size)
var offset: [Float] = [startingOffset[0], startingOffset[1]]
var zoom: Float = startingZoom
// Depending on the zoom the mximum number of iterations must be adapted to get more detail as we zzoom in
// The solution is not perfect, so a control has been added to increase/decrease the number of iterations with UP/DOWN keys
// C uses 43 and 22.0 on platforms other than desktop; raylib-swift builds for desktop only.
// maxIterations is sent as an int uniform, so it's an Int32
var maxIterations: Int32 = 333
var maxIterationsMultiplier: Float = 166.5

// Get variable (uniform) locations on the shader to connect with the program
// NOTE: If uniform variable could not be found in the shader, function returns -1
let zoomLoc: Int = GetShaderLocation(shader, "zoom")
let offsetLoc: Int = GetShaderLocation(shader, "offset")
let maxIterationsLoc: Int = GetShaderLocation(shader, "maxIterations")

// Upload the shader uniform values!
SetShaderValue(shader, zoomLoc, &zoom, .float)
SetShaderValue(shader, offsetLoc, offset, .vec2)
SetShaderValue(shader, maxIterationsLoc, &maxIterations, .int)

var showControls = true  // Show controls

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    var updateShader = false

    // Press [1 - 6] to reset c to a point of interest
    if IsKeyPressed(.one) || IsKeyPressed(.two) || IsKeyPressed(.three) || IsKeyPressed(.four) || IsKeyPressed(.five) || IsKeyPressed(.six) {
        var interestIndex = 0
        if IsKeyPressed(.one) { interestIndex = 0 }
        else if IsKeyPressed(.two) { interestIndex = 1 }
        else if IsKeyPressed(.three) { interestIndex = 2 }
        else if IsKeyPressed(.four) { interestIndex = 3 }
        else if IsKeyPressed(.five) { interestIndex = 4 }
        else if IsKeyPressed(.six) { interestIndex = 5 }

        offset[0] = pointsOfInterest[interestIndex][0]
        offset[1] = pointsOfInterest[interestIndex][1]
        zoom = pointsOfInterest[interestIndex][2]
        updateShader = true
    }

    // If "R" is pressed, reset zoom and offset
    if IsKeyPressed(.r) {
        offset[0] = startingOffset[0]
        offset[1] = startingOffset[1]
        zoom = startingZoom
        updateShader = true
    }

    if IsKeyPressed(.f1) { showControls = !showControls }  // Toggle whether or not to show controls

    // Change number of max iterations with UP and DOWN keys
    // WARNING: Increasing the number of max iterations greatly impacts performance
    if IsKeyPressed(.up) {
        maxIterationsMultiplier *= 1.4
        updateShader = true
    } else if IsKeyPressed(.down) {
        maxIterationsMultiplier /= 1.4
        updateShader = true
    }

    // If either left or right button is pressed, zoom in/out
    if IsMouseButtonDown(.left) || IsMouseButtonDown(.right) {
        // Change zoom. If Mouse left -> zoom in. Mouse right -> zoom out
        zoom *= IsMouseButtonDown(.left) ? zoomSpeed : (1.0/zoomSpeed)

        let mousePos: Vector2 = GetMousePosition()
        var offsetVelocity: Vector2 = Vector2()
        // Find the velocity at which to change the camera. Take the distance of the mouse
        // From the center of the screen as the direction, and adjust magnitude based on the current zoom
        offsetVelocity.x = (mousePos.x/Float(screenWidth) - 0.5)*offsetSpeedMul/zoom
        offsetVelocity.y = (mousePos.y/Float(screenHeight) - 0.5)*offsetSpeedMul/zoom

        // Apply move velocity to camera
        offset[0] += GetFrameTime()*offsetVelocity.x
        offset[1] += GetFrameTime()*offsetVelocity.y

        updateShader = true
    }

    // In case a parameter has been changed, update the shader values
    if updateShader {
        // As we zoom in, increase the number of max iterations to get more detail
        // Aproximate formula, but it works-ish
        maxIterations = Int32(sqrtf(2.0*sqrtf(fabsf(1.0 - sqrtf(37.5*zoom))))*maxIterationsMultiplier)

        // Update the shader uniform values!
        SetShaderValue(shader, zoomLoc, &zoom, .float)
        SetShaderValue(shader, offsetLoc, offset, .vec2)
        SetShaderValue(shader, maxIterationsLoc, &maxIterations, .int)
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // Using a render texture to draw Mandelbrot set
    BeginTextureMode(target)  // Enable drawing to texture
        ClearBackground(.black)  // Clear the render texture

        // Draw a rectangle in shader mode to be used as shader canvas
        // NOTE: Rectangle uses font white character texture coordinates,
        // So shader can not be applied here directly because input vertexTexCoord
        // Do not represent full screen coordinates (space where want to apply shader)
        DrawRectangle(0, 0, GetScreenWidth(), GetScreenHeight(), .black)
    EndTextureMode()

    BeginDrawing()
        ClearBackground(.black)  // Clear screen background

        // Draw the saved texture and rendered mandelbrot set with shader
        // NOTE: We do not invert texture on Y, already considered inside shader
        BeginShaderMode(shader)
            // WARNING: If FLAG_WINDOW_HIGHDPI is enabled, HighDPI monitor scaling should be considered
            // When rendering the RenderTexture2D to fit in the HighDPI scaled Window
            DrawTextureEx(target.texture, Vector2(x: 0.0, y: 0.0), 0.0, 1.0, .white)
        EndShaderMode()

        if showControls {
            DrawText("Press Mouse buttons right/left to zoom in/out and move", 10, 15, 10, .rayWhite)
            DrawText("Press F1 to toggle these controls", 10, 30, 10, .rayWhite)
            DrawText("Press [1 - 6] to change point of interest", 10, 45, 10, .rayWhite)
            DrawText("Press UP | DOWN to change number of iterations", 10, 60, 10, .rayWhite)
            DrawText("Press R to recenter the camera", 10, 75, 10, .rayWhite)
        }
    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader
UnloadRenderTexture(target)  // Unload render texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
