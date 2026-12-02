/*******************************************************************************************
*
*   raylib [shaders] example - julia set
*
*   Example complexity rating: [★★★☆] 3/4
*
*   NOTE: This example requires raylib OpenGL 3.3 or ES2 versions for shaders support,
*         OpenGL 1.1 does not support shaders, recompile raylib to OpenGL 3.3 version
*
*   NOTE: Shaders used in this example are #version 330 (OpenGL 3.3)
*
*   Example originally created with raylib 2.5, last time updated with raylib 4.0
*
*   Example contributed by Josh Colclough (@joshcol9232) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 Josh Colclough (@joshcol9232) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_julia_set.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shaders are included.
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

// A few good julia sets
let pointsOfInterest: [[Float]] = [
    [-0.348827, 0.607167],
    [-0.786268, 0.169728],
    [-0.8, 0.156],
    [0.285, 0.0],
    [-0.835, -0.2321],
    [-0.70176, -0.3842],
]

let screenWidth = 800
let screenHeight = 450
let zoomSpeed: Float = 1.01
let offsetSpeedMul: Float = 2.0

let startingZoom: Float = 0.75

// Initialization
//--------------------------------------------------------------------------------------
InitWindow(screenWidth, screenHeight, "raylib [shaders] example - julia set")

// Load julia set shader
// NOTE: Defining 0 (NULL) for vertex shader forces usage of internal default vertex shader
let shader: Shader = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/julia_set.fs"))

// Create a RenderTexture2D to be used for render to texture
let target: RenderTexture2D = LoadRenderTexture(GetScreenWidth(), GetScreenHeight())

// c constant to use in z^2 + c
var c: [Float] = [pointsOfInterest[0][0], pointsOfInterest[0][1]]

// Offset and zoom to draw the julia set at. (centered on screen and default size)
var offset: [Float] = [0.0, 0.0]
var zoom: Float = startingZoom

// Get variable (uniform) locations on the shader to connect with the program
// NOTE: If uniform variable could not be found in the shader, function returns -1
let cLoc: Int = GetShaderLocation(shader, "c")
let zoomLoc: Int = GetShaderLocation(shader, "zoom")
let offsetLoc: Int = GetShaderLocation(shader, "offset")

// Upload the shader uniform values!
SetShaderValue(shader, cLoc, c, .vec2)
SetShaderValue(shader, zoomLoc, &zoom, .float)
SetShaderValue(shader, offsetLoc, offset, .vec2)

var incrementSpeed = 0  // Multiplier of speed to change c value
var showControls = true  // Show controls

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Press [1 - 6] to reset c to a point of interest
    if IsKeyPressed(.one) || IsKeyPressed(.two) || IsKeyPressed(.three) || IsKeyPressed(.four) || IsKeyPressed(.five) || IsKeyPressed(.six) {
        // C copies the two components one at a time; assigning the pair does the same
        if IsKeyPressed(.one) { c = pointsOfInterest[0] }
        else if IsKeyPressed(.two) { c = pointsOfInterest[1] }
        else if IsKeyPressed(.three) { c = pointsOfInterest[2] }
        else if IsKeyPressed(.four) { c = pointsOfInterest[3] }
        else if IsKeyPressed(.five) { c = pointsOfInterest[4] }
        else if IsKeyPressed(.six) { c = pointsOfInterest[5] }

        SetShaderValue(shader, cLoc, c, .vec2)
    }

    // If "R" is pressed, reset zoom and offset
    if IsKeyPressed(.r) {
        zoom = startingZoom
        offset[0] = 0.0
        offset[1] = 0.0
        SetShaderValue(shader, zoomLoc, &zoom, .float)
        SetShaderValue(shader, offsetLoc, offset, .vec2)
    }

    if IsKeyPressed(.space) { incrementSpeed = 0 }  // Pause animation (c change)
    if IsKeyPressed(.f1) { showControls = !showControls }  // Toggle whether or not to show controls

    if IsKeyPressed(.right) { incrementSpeed += 1 }
    else if IsKeyPressed(.left) { incrementSpeed -= 1 }

    // If either left or right button is pressed, zoom in/out
    if IsMouseButtonDown(.left) || IsMouseButtonDown(.right) {
        // Change zoom. If Mouse left -> zoom in. Mouse right -> zoom out
        zoom *= IsMouseButtonDown(.left) ? zoomSpeed : 1.0/zoomSpeed

        let mousePos: Vector2 = GetMousePosition()
        var offsetVelocity: Vector2 = Vector2()
        // Find the velocity at which to change the camera. Take the distance of the mouse
        // from the center of the screen as the direction, and adjust magnitude based on the current zoom
        offsetVelocity.x = (mousePos.x/Float(screenWidth) - 0.5)*offsetSpeedMul/zoom
        offsetVelocity.y = (mousePos.y/Float(screenHeight) - 0.5)*offsetSpeedMul/zoom

        // Apply move velocity to camera
        offset[0] += GetFrameTime()*offsetVelocity.x
        offset[1] += GetFrameTime()*offsetVelocity.y

        // Update the shader uniform values!
        SetShaderValue(shader, zoomLoc, &zoom, .float)
        SetShaderValue(shader, offsetLoc, offset, .vec2)
    }

    // Increment c value with time
    let dc: Float = GetFrameTime()*Float(incrementSpeed)*0.0005
    c[0] += dc
    c[1] += dc
    SetShaderValue(shader, cLoc, c, .vec2)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    // Using a render texture to draw Julia set
    BeginTextureMode(target)  // Enable drawing to texture
        ClearBackground(.black)  // Clear the render texture

        // Draw a rectangle in shader mode to be used as shader canvas
        // NOTE: Rectangle uses font white character texture coordinates,
        // so shader can not be applied here directly because input vertexTexCoord
        // do not represent full screen coordinates (space where want to apply shader)
        DrawRectangle(0, 0, GetScreenWidth(), GetScreenHeight(), .black)
    EndTextureMode()

    BeginDrawing()
        ClearBackground(.black)  // Clear screen background

        // Draw the saved texture and rendered julia set with shader
        // NOTE: We do not invert texture on Y, already considered inside shader
        BeginShaderMode(shader)
            // WARNING: If FLAG_WINDOW_HIGHDPI is enabled, HighDPI monitor scaling should be considered
            // when rendering the RenderTexture2D to fit in the HighDPI scaled Window
            DrawTextureEx(target.texture, Vector2(x: 0.0, y: 0.0), 0.0, 1.0, .white)
        EndShaderMode()

        if showControls {
            DrawText("Press Mouse buttons right/left to zoom in/out and move", 10, 15, 10, .rayWhite)
            DrawText("Press KEY_F1 to toggle these controls", 10, 30, 10, .rayWhite)
            DrawText("Press KEYS [1 - 6] to change point of interest", 10, 45, 10, .rayWhite)
            DrawText("Press KEY_LEFT | KEY_RIGHT to change speed", 10, 60, 10, .rayWhite)
            DrawText("Press KEY_SPACE to stop movement animation", 10, 75, 10, .rayWhite)
            DrawText("Press KEY_R to recenter the camera", 10, 90, 10, .rayWhite)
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
