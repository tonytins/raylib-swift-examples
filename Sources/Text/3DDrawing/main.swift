/*******************************************************************************************
*
*   raylib [text] example - 3d drawing
*
*   Example complexity rating: [★★★★] 4/4
*
*   NOTE: Draw a 2D text in 3D space, each letter is drawn in a quad (or 2 quads if backface is set)
*   where the texture coodinates of each quad map to the texture coordinates of the glyphs
*   inside the font texture
*
*   A more efficient approach, i believe, would be to render the text in a render texture and
*   map that texture to a plane and render that, or maybe a shader but my method allows more
*   flexibility...for example to change position of each letter individually to make somethink
*   like a wavy text effect
*
*   Special thanks to:
*        @Nighten for the DrawTextStyle() code https://github.com/NightenDushi/Raylib_DrawTextStyle
*        Chris Camacho (codifies - http://bedroomcoders.co.uk/) for the alpha discard shader
*
*   Example originally created with raylib 3.5, last time updated with raylib 4.0
*
*   Example contributed by Vlad Adrian (@demizdor) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2021-2025 Vlad Adrian (@demizdor)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_3d_drawing.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; only the desktop (GLSL 330)
*   shader is included; typing and backspace work on whole characters instead of bytes.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/text folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shader is copied.
let GLSL_VERSION = 330

//--------------------------------------------------------------------------------------
// Global variables
//--------------------------------------------------------------------------------------
let LETTER_BOUNDRY_SIZE: Float = 0.25
let TEXT_MAX_LAYERS = 32
let LETTER_BOUNDRY_COLOR = Color.violet

var SHOW_LETTER_BOUNDRY = false
var SHOW_TEXT_BOUNDRY = false

//--------------------------------------------------------------------------------------
// Types and Structures Definition
//--------------------------------------------------------------------------------------
// Configuration structure for waving the text
struct WaveTextConfig {
    var waveRange = Vector3()
    var waveSpeed = Vector3()
    var waveOffset = Vector3()
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags([.msaa4xHint, .vsyncHint])
InitWindow(screenWidth, screenHeight, "raylib [text] example - 3d drawing")

var spin = true  // Spin the camera?
var multicolor = false  // Multicolor mode

// Define the camera to look into our 3d world
var camera = Camera3D()
camera.position = Vector3(x: -10.0, y: 15.0, z: -10.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

var camera_mode: CameraMode = .orbital

let cubePosition = Vector3(x: 0.0, y: 1.0, z: 0.0)
let cubeSize = Vector3(x: 2.0, y: 2.0, z: 2.0)

// Use the default font
var font = GetFontDefault()
var fontSize: Float = 0.8
var fontSpacing: Float = 0.05
var lineSpacing: Float = -0.1

// Set the text (using markdown!)
// C keeps the text in a char[64]; the String here is capped at the same 63 bytes.
let TEXT_MAX_BYTES = 63
var text = "Hello ~~World~~ in 3D!"
var tbox = Vector3()
var layers = 1
var quads = 0
var layerDistance: Float = 0.01

var wcfg = WaveTextConfig()
wcfg.waveSpeed.x = 3.0; wcfg.waveSpeed.y = 3.0; wcfg.waveSpeed.z = 0.5
wcfg.waveOffset.x = 0.35; wcfg.waveOffset.y = 0.35; wcfg.waveOffset.z = 0.35
wcfg.waveRange.x = 0.45; wcfg.waveRange.y = 0.45; wcfg.waveRange.z = 0.45

var time: Float = 0.0

// Setup a light and dark color
var light = Color.maroon
var dark = Color.red

// Load the alpha discard shader
let alphaDiscard = LoadShader(nil, resourcePath("shaders/glsl\(GLSL_VERSION)/alpha_discard.fs"))

// Array filled with multiple random colors (when multicolor mode is set)
var multi = Array(repeating: Color(), count: TEXT_MAX_LAYERS)

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, camera_mode)

    // Handle font files dropped
    if IsFileDropped() {
        let droppedFiles = LoadDroppedFiles()

        // NOTE: We only support first ttf file dropped
        // LoadFontEx() takes nil codepoints, so it calls raylib's Int32 version: raylib-swift's
        // Int overload takes a non-optional pointer.
        if IsFileExtension(droppedFiles.paths[0], ".ttf") {
            UnloadFont(font)
            font = LoadFontEx(droppedFiles.paths[0], Int32(fontSize), nil, 0)
        } else if IsFileExtension(droppedFiles.paths[0], ".fnt") {
            UnloadFont(font)
            font = LoadFont(droppedFiles.paths[0])
            fontSize = Float(font.baseSize)
        }

        UnloadDroppedFiles(droppedFiles)  // Unload filepaths from memory
    }

    // Handle Events
    if IsKeyPressed(.f1) { SHOW_LETTER_BOUNDRY = !SHOW_LETTER_BOUNDRY }
    if IsKeyPressed(.f2) { SHOW_TEXT_BOUNDRY = !SHOW_TEXT_BOUNDRY }
    if IsKeyPressed(.f3) {
        // Handle camera change
        spin = !spin
        // we need to reset the camera when changing modes
        camera = Camera3D()
        camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
        camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
        camera.fovy = 45.0  // Camera field-of-view Y
        camera.projection = .perspective  // Camera mode type

        if spin {
            camera.position = Vector3(x: -10.0, y: 15.0, z: -10.0)  // Camera position
            camera_mode = .orbital
        } else {
            camera.position = Vector3(x: 10.0, y: 10.0, z: -10.0)  // Camera position
            camera_mode = .free
        }
    }

    // Handle clicking the cube
    if IsMouseButtonPressed(.left) {
        let ray = GetScreenToWorldRay(GetMousePosition(), camera)

        // Check collision between ray and box
        let collision = GetRayCollisionBox(ray,
                        BoundingBox(min: Vector3(x: cubePosition.x - cubeSize.x/2, y: cubePosition.y - cubeSize.y/2, z: cubePosition.z - cubeSize.z/2),
                                    max: Vector3(x: cubePosition.x + cubeSize.x/2, y: cubePosition.y + cubeSize.y/2, z: cubePosition.z + cubeSize.z/2)))
        if collision.hit {
            // Generate new random colors
            light = GenerateRandomColor(0.5, 0.78)
            dark = GenerateRandomColor(0.4, 0.58)
        }
    }

    // Handle text layers changes
    if IsKeyPressed(.home) { if layers > 1 { layers -= 1 } }
    else if IsKeyPressed(.end) { if layers < TEXT_MAX_LAYERS { layers += 1 } }

    // Handle text changes
    if IsKeyPressed(.left) { fontSize -= 0.5 }
    else if IsKeyPressed(.right) { fontSize += 0.5 }
    else if IsKeyPressed(.up) { fontSpacing -= 0.1 }
    else if IsKeyPressed(.down) { fontSpacing += 0.1 }
    else if IsKeyPressed(.pageUp) { lineSpacing -= 0.1 }
    else if IsKeyPressed(.pageDown) { lineSpacing += 0.1 }
    else if IsKeyDown(.insert) { layerDistance -= 0.001 }
    else if IsKeyDown(.delete) { layerDistance += 0.001 }
    else if IsKeyPressed(.tab) {
        multicolor = !multicolor  // Enable /disable multicolor mode

        if multicolor {
            // Fill color array with random colors
            for i in 0..<TEXT_MAX_LAYERS {
                multi[i] = GenerateRandomColor(0.5, 0.8)
                multi[i].a = UInt8(GetRandomValue(0, 255))
            }
        }
    }

    // Handle text input
    // C works on bytes: backspace drops the last byte, and a typed character is stored as
    // one char, which cuts non-ASCII characters. Here both work on whole characters.
    let ch = GetCharPressed()
    if IsKeyPressed(.backspace) {
        // Remove last char
        if !text.isEmpty { text.removeLast() }
    } else if IsKeyPressed(.enter) {
        // handle newline
        if text.utf8.count < TEXT_MAX_BYTES { text.append("\n") }
    } else if let ch {
        // append only printable chars
        if text.utf8.count + String(ch).utf8.count <= TEXT_MAX_BYTES { text.unicodeScalars.append(ch) }
    }

    // Measure 3D text so we can center it
    tbox = MeasureTextWave3D(font, text, fontSize, fontSpacing, lineSpacing)

    quads = 0  // Reset quad counter
    time += GetFrameTime()  // Update timer needed by `DrawTextWave3D()`
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)
            DrawCubeV(cubePosition, cubeSize, dark)
            DrawCubeWires(cubePosition, 2.1, 2.1, 2.1, light)

            DrawGrid(10, 2.0)

            // Use a shader to handle the depth buffer issue with transparent textures
            // NOTE: more info at https://bedroomcoders.co.uk/posts/198
            BeginShaderMode(alphaDiscard)

                // Draw the 3D text above the red cube
                rlPushMatrix()
                    rlRotatef(90.0, 1.0, 0.0, 0.0)
                    rlRotatef(90.0, 0.0, 0.0, -1.0)

                    for i in 0..<layers {
                        var clr = light
                        if multicolor { clr = multi[i] }
                        DrawTextWave3D(font, text, Vector3(x: -tbox.x/2.0, y: layerDistance*Float(i), z: -4.5), fontSize, fontSpacing, lineSpacing, true, wcfg, time, clr)
                    }

                    // Draw the text boundry if set
                    if SHOW_TEXT_BOUNDRY { DrawCubeWiresV(Vector3(x: 0.0, y: 0.0, z: -4.5 + tbox.z/2), tbox, dark) }
                rlPopMatrix()

                // Don't draw the letter boundries for the 3D text below
                let slb = SHOW_LETTER_BOUNDRY
                SHOW_LETTER_BOUNDRY = false

                // Draw 3D options (use default font)
                rlPushMatrix()
                    rlRotatef(180.0, 0.0, 1.0, 0.0)
                    var opt = TextFormat("< SIZE: %2.1f >", fontSize)
                    quads += opt.utf8.count
                    var m = MeasureTextEx(GetFontDefault(), opt, 0.8, 0.1)
                    var pos = Vector3(x: -m.x/2.0, y: 0.01, z: 2.0)
                    DrawText3D(GetFontDefault(), opt, pos, 0.8, 0.1, 0.0, false, .blue)
                    pos.z += 0.5 + m.y

                    opt = TextFormat("< SPACING: %2.1f >", fontSpacing)
                    quads += opt.utf8.count
                    m = MeasureTextEx(GetFontDefault(), opt, 0.8, 0.1)
                    pos.x = -m.x/2.0
                    DrawText3D(GetFontDefault(), opt, pos, 0.8, 0.1, 0.0, false, .blue)
                    pos.z += 0.5 + m.y

                    opt = TextFormat("< LINE: %2.1f >", lineSpacing)
                    quads += opt.utf8.count
                    m = MeasureTextEx(GetFontDefault(), opt, 0.8, 0.1)
                    pos.x = -m.x/2.0
                    DrawText3D(GetFontDefault(), opt, pos, 0.8, 0.1, 0.0, false, .blue)
                    pos.z += 0.5 + m.y

                    opt = "< LBOX: \(slb ? " ON" : "OFF") >"  // %3s pads to three characters
                    quads += opt.utf8.count
                    m = MeasureTextEx(GetFontDefault(), opt, 0.8, 0.1)
                    pos.x = -m.x/2.0
                    DrawText3D(GetFontDefault(), opt, pos, 0.8, 0.1, 0.0, false, .red)
                    pos.z += 0.5 + m.y

                    opt = "< TBOX: \(SHOW_TEXT_BOUNDRY ? " ON" : "OFF") >"
                    quads += opt.utf8.count
                    m = MeasureTextEx(GetFontDefault(), opt, 0.8, 0.1)
                    pos.x = -m.x/2.0
                    DrawText3D(GetFontDefault(), opt, pos, 0.8, 0.1, 0.0, false, .red)
                    pos.z += 0.5 + m.y

                    opt = TextFormat("< LAYER DISTANCE: %.3f >", layerDistance)
                    quads += opt.utf8.count
                    m = MeasureTextEx(GetFontDefault(), opt, 0.8, 0.1)
                    pos.x = -m.x/2.0
                    DrawText3D(GetFontDefault(), opt, pos, 0.8, 0.1, 0.0, false, .darkPurple)
                rlPopMatrix()

                // Draw 3D info text (use default font)
                opt = "All the text displayed here is in 3D"
                quads += 36
                m = MeasureTextEx(GetFontDefault(), opt, 1.0, 0.05)
                pos = Vector3(x: -m.x/2.0, y: 0.01, z: 2.0)
                DrawText3D(GetFontDefault(), opt, pos, 1.0, 0.05, 0.0, false, .darkBlue)
                pos.z += 1.5 + m.y

                opt = "press [Left]/[Right] to change the font size"
                quads += 44
                m = MeasureTextEx(GetFontDefault(), opt, 0.6, 0.05)
                pos.x = -m.x/2.0
                DrawText3D(GetFontDefault(), opt, pos, 0.6, 0.05, 0.0, false, .darkBlue)
                pos.z += 0.5 + m.y

                opt = "press [Up]/[Down] to change the font spacing"
                quads += 44
                m = MeasureTextEx(GetFontDefault(), opt, 0.6, 0.05)
                pos.x = -m.x/2.0
                DrawText3D(GetFontDefault(), opt, pos, 0.6, 0.05, 0.0, false, .darkBlue)
                pos.z += 0.5 + m.y

                opt = "press [PgUp]/[PgDown] to change the line spacing"
                quads += 48
                m = MeasureTextEx(GetFontDefault(), opt, 0.6, 0.05)
                pos.x = -m.x/2.0
                DrawText3D(GetFontDefault(), opt, pos, 0.6, 0.05, 0.0, false, .darkBlue)
                pos.z += 0.5 + m.y

                opt = "press [F1] to toggle the letter boundry"
                quads += 39
                m = MeasureTextEx(GetFontDefault(), opt, 0.6, 0.05)
                pos.x = -m.x/2.0
                DrawText3D(GetFontDefault(), opt, pos, 0.6, 0.05, 0.0, false, .darkBlue)
                pos.z += 0.5 + m.y

                opt = "press [F2] to toggle the text boundry"
                quads += 37
                m = MeasureTextEx(GetFontDefault(), opt, 0.6, 0.05)
                pos.x = -m.x/2.0
                DrawText3D(GetFontDefault(), opt, pos, 0.6, 0.05, 0.0, false, .darkBlue)

                SHOW_LETTER_BOUNDRY = slb
            EndShaderMode()

        EndMode3D()

        // Draw 2D info text & stats
        DrawText("Drag & drop a font file to change the font!\nType something, see what happens!\n\n" +
        "Press [F3] to toggle the camera", 10, 35, 10, .black)

        quads += text.utf8.count*2*layers
        // %s needs a C string, so the camera name goes straight into the format, and %i reads
        // a C int, so the counts are passed as Int32
        var tmp = TextFormat("%2i layer(s) | \(spin ? "ORBITAL" : "FREE") camera | %4i quads (%4i verts)", Int32(layers), Int32(quads), Int32(quads*4))
        var width = MeasureText(tmp, 10)
        DrawText(tmp, screenWidth - 20 - width, 10, 10, .darkGreen)

        tmp = "[Home]/[End] to add/remove 3D text layers"
        width = MeasureText(tmp, 10)
        DrawText(tmp, screenWidth - 20 - width, 25, 10, .darkGray)

        tmp = "[Insert]/[Delete] to increase/decrease distance between layers"
        width = MeasureText(tmp, 10)
        DrawText(tmp, screenWidth - 20 - width, 40, 10, .darkGray)

        tmp = "click the [CUBE] for a random color"
        width = MeasureText(tmp, 10)
        DrawText(tmp, screenWidth - 20 - width, 55, 10, .darkGray)

        tmp = "[Tab] to toggle multicolor mode"
        width = MeasureText(tmp, 10)
        DrawText(tmp, screenWidth - 20 - width, 70, 10, .darkGray)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(font)
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//--------------------------------------------------------------------------------------
// Module Functions Definitions
//--------------------------------------------------------------------------------------
// C walks each text's UTF-8 bytes with GetCodepoint(); these functions do the same over
// the bytes of a Swift String, with a terminator so reading one past the end gives 0.

// Draw codepoint at specified position in 3D space
@MainActor
func DrawTextCodepoint3D(_ font: Font, _ codepoint: Int, _ position: Vector3, _ fontSize: Float, _ backface: Bool, _ tint: Color) {
    // Character index position in sprite font
    // NOTE: In case a codepoint is not available in the font, index returned points to '?'
    let index = GetGlyphIndex(font, codepoint)
    let scale = fontSize/Float(font.baseSize)
    let glyphPadding = Float(font.glyphPadding)

    // Character destination rectangle on screen
    // NOTE: We consider charsPadding on drawing
    var position = position
    position.x += Float(font.glyphs[index].offsetX - font.glyphPadding)*scale
    position.z += Float(font.glyphs[index].offsetY - font.glyphPadding)*scale

    // Character source rectangle from font texture atlas
    // NOTE: We consider chars padding when drawing, it could be required for outline/glow shader effects
    let srcRec = Rectangle(x: font.recs[index].x - glyphPadding, y: font.recs[index].y - glyphPadding,
                           width: font.recs[index].width + 2.0*glyphPadding, height: font.recs[index].height + 2.0*glyphPadding)

    let width = (font.recs[index].width + 2.0*glyphPadding)*scale
    let height = (font.recs[index].height + 2.0*glyphPadding)*scale

    if font.texture.id > 0 {
        let x: Float = 0.0
        let y: Float = 0.0
        let z: Float = 0.0

        // normalized texture coordinates of the glyph inside the font texture (0.0f -> 1.0f)
        let tx = srcRec.x/Float(font.texture.width)
        let ty = srcRec.y/Float(font.texture.height)
        let tw = (srcRec.x + srcRec.width)/Float(font.texture.width)
        let th = (srcRec.y + srcRec.height)/Float(font.texture.height)

        if SHOW_LETTER_BOUNDRY { DrawCubeWiresV(Vector3(x: position.x + width/2, y: position.y, z: position.z + height/2), Vector3(x: width, y: LETTER_BOUNDRY_SIZE, z: height), LETTER_BOUNDRY_COLOR) }

        _ = rlCheckRenderBatchLimit(4 + (backface ? 4 : 0))
        rlSetTexture(font.texture.id)

        rlPushMatrix()
            rlTranslatef(position.x, position.y, position.z)

            rlBegin(RL_QUADS)
                rlColor4ub(tint.r, tint.g, tint.b, tint.a)

                // Front Face
                rlNormal3f(0.0, 1.0, 0.0)  // Normal Pointing Up
                rlTexCoord2f(tx, ty); rlVertex3f(x, y, z)  // Top Left Of The Texture and Quad
                rlTexCoord2f(tx, th); rlVertex3f(x, y, z + height)  // Bottom Left Of The Texture and Quad
                rlTexCoord2f(tw, th); rlVertex3f(x + width, y, z + height)  // Bottom Right Of The Texture and Quad
                rlTexCoord2f(tw, ty); rlVertex3f(x + width, y, z)  // Top Right Of The Texture and Quad

                if backface {
                    // Back Face
                    rlNormal3f(0.0, -1.0, 0.0)  // Normal Pointing Down
                    rlTexCoord2f(tx, ty); rlVertex3f(x, y, z)  // Top Right Of The Texture and Quad
                    rlTexCoord2f(tw, ty); rlVertex3f(x + width, y, z)  // Top Left Of The Texture and Quad
                    rlTexCoord2f(tw, th); rlVertex3f(x + width, y, z + height)  // Bottom Left Of The Texture and Quad
                    rlTexCoord2f(tx, th); rlVertex3f(x, y, z + height)  // Bottom Right Of The Texture and Quad
                }
            rlEnd()
        rlPopMatrix()

        rlSetTexture(0)
    }
}

// Draw a 2D text in 3D space
@MainActor
func DrawText3D(_ font: Font, _ text: String, _ position: Vector3, _ fontSize: Float, _ fontSpacing: Float, _ lineSpacing: Float, _ backface: Bool, _ tint: Color) {
    let bytes = Array(text.utf8CString)
    let length = bytes.count - 1  // Total length in bytes of the text, scanned by codepoints in loop

    var textOffsetY: Float = 0.0  // Offset between lines (on line break '\n')
    var textOffsetX: Float = 0.0  // Offset X to next character to draw

    let scale = fontSize/Float(font.baseSize)

    var i = 0
    while i < length {
        // Get next codepoint from byte string and glyph index in font
        var codepointByteCount: Int32 = 0
        let codepoint = bytes.withUnsafeBufferPointer { GetCodepoint($0.baseAddress! + i, &codepointByteCount) }
        let index = GetGlyphIndex(font, codepoint)

        // NOTE: Normally we exit the decoding sequence as soon as a bad byte is found (and return 0x3f)
        // but we need to draw all of the bad bytes using the '?' symbol moving one byte
        if codepoint == 0x3f { codepointByteCount = 1 }

        if codepoint == 0x0a {  // '\n'
            // NOTE: Fixed line spacing of 1.5 line-height
            // TODO: Support custom line spacing defined by user
            textOffsetY += fontSize + lineSpacing
            textOffsetX = 0.0
        } else {
            if (codepoint != 0x20) && (codepoint != 0x09) {  // ' ', '\t'
                DrawTextCodepoint3D(font, codepoint, Vector3(x: position.x + textOffsetX, y: position.y, z: position.z + textOffsetY), fontSize, backface, tint)
            }

            if font.glyphs[index].advanceX == 0 { textOffsetX += font.recs[index].width*scale + fontSpacing }
            else { textOffsetX += Float(font.glyphs[index].advanceX)*scale + fontSpacing }
        }

        i += Int(codepointByteCount)  // Move text bytes counter to next codepoint
    }
}

// Draw a 2D text in 3D space and wave the parts that start with `~~` and end with `~~`
// This is a modified version of the original code by @Nighten found here https://github.com/NightenDushi/Raylib_DrawTextStyle
@MainActor
func DrawTextWave3D(_ font: Font, _ text: String, _ position: Vector3, _ fontSize: Float, _ fontSpacing: Float, _ lineSpacing: Float, _ backface: Bool, _ config: WaveTextConfig, _ time: Float, _ tint: Color) {
    let bytes = Array(text.utf8CString)
    let length = bytes.count - 1  // Total length in bytes of the text, scanned by codepoints in loop

    var textOffsetY: Float = 0.0  // Offset between lines (on line break '\n')
    var textOffsetX: Float = 0.0  // Offset X to next character to draw

    let scale = fontSize/Float(font.baseSize)

    var wave = false

    var i = 0, k = 0
    while i < length {
        // Get next codepoint from byte string and glyph index in font
        var codepointByteCount: Int32 = 0
        let codepoint = bytes.withUnsafeBufferPointer { GetCodepoint($0.baseAddress! + i, &codepointByteCount) }
        let index = GetGlyphIndex(font, codepoint)

        // NOTE: Normally we exit the decoding sequence as soon as a bad byte is found (and return 0x3f)
        // but we need to draw all of the bad bytes using the '?' symbol moving one byte
        if codepoint == 0x3f { codepointByteCount = 1 }

        if codepoint == 0x0a {  // '\n'
            // NOTE: Fixed line spacing of 1.5 line-height
            // TODO: Support custom line spacing defined by user
            textOffsetY += fontSize + lineSpacing
            textOffsetX = 0.0
            k = 0
        } else if codepoint == 0x7e {  // '~'
            if bytes.withUnsafeBufferPointer({ GetCodepoint($0.baseAddress! + i + 1, &codepointByteCount) }) == 0x7e {
                codepointByteCount += 1
                wave = !wave
            }
        } else {
            if (codepoint != 0x20) && (codepoint != 0x09) {  // ' ', '\t'
                var pos = position
                if wave {  // Apply the wave effect
                    pos.x += sinf(time*config.waveSpeed.x - Float(k)*config.waveOffset.x)*config.waveRange.x
                    pos.y += sinf(time*config.waveSpeed.y - Float(k)*config.waveOffset.y)*config.waveRange.y
                    pos.z += sinf(time*config.waveSpeed.z - Float(k)*config.waveOffset.z)*config.waveRange.z
                }

                DrawTextCodepoint3D(font, codepoint, Vector3(x: pos.x + textOffsetX, y: pos.y, z: pos.z + textOffsetY), fontSize, backface, tint)
            }

            if font.glyphs[index].advanceX == 0 { textOffsetX += font.recs[index].width*scale + fontSpacing }
            else { textOffsetX += Float(font.glyphs[index].advanceX)*scale + fontSpacing }
        }

        i += Int(codepointByteCount)  // Move text bytes counter to next codepoint
        k += 1
    }
}

// Measure a text in 3D ignoring the `~~` chars
func MeasureTextWave3D(_ font: Font, _ text: String, _ fontSize: Float, _ fontSpacing: Float, _ lineSpacing: Float) -> Vector3 {
    let bytes = Array(text.utf8CString)
    let len = bytes.count - 1
    var tempLen = 0  // Used to count longer text line num chars
    var lenCounter = 0

    var tempTextWidth: Float = 0.0  // Used to count longer text line width

    let scale = fontSize/Float(font.baseSize)
    var textHeight = scale
    var textWidth: Float = 0.0

    var letter = 0  // Current character
    var index = 0  // Index position in sprite font

    var i = 0
    while i < len {
        var next: Int32 = 0
        letter = bytes.withUnsafeBufferPointer { GetCodepoint($0.baseAddress! + i, &next) }
        index = GetGlyphIndex(font, letter)

        // NOTE: normally we exit the decoding sequence as soon as a bad byte is found (and return 0x3f)
        // but we need to draw all of the bad bytes using the '?' symbol so to not skip any we set next = 1
        if letter == 0x3f { next = 1 }
        i += Int(next) - 1

        if letter != 0x0a {  // '\n'
            if letter == 0x7e && bytes.withUnsafeBufferPointer({ GetCodepoint($0.baseAddress! + i + 1, &next) }) == 0x7e {  // "~~"
                i += 1
            } else {
                lenCounter += 1
                if font.glyphs[index].advanceX != 0 { textWidth += Float(font.glyphs[index].advanceX)*scale }
                else { textWidth += (font.recs[index].width + Float(font.glyphs[index].offsetX))*scale }
            }
        } else {
            if tempTextWidth < textWidth { tempTextWidth = textWidth }
            lenCounter = 0
            textWidth = 0.0
            textHeight += fontSize + lineSpacing
        }

        if tempLen < lenCounter { tempLen = lenCounter }

        i += 1  // C's for loop steps i at the end of each pass
    }

    if tempTextWidth < textWidth { tempTextWidth = textWidth }

    var vec = Vector3()
    vec.x = tempTextWidth + Float(tempLen - 1)*fontSpacing  // Adds chars spacing to measure
    vec.y = 0.25
    vec.z = textHeight

    return vec
}

// Generates a nice color with a random hue
func GenerateRandomColor(_ s: Float, _ v: Float) -> Color {
    let Phi: Float = 0.618033988749895  // Golden ratio conjugate
    var h = Float(GetRandomValue(0, 360))
    h = fmodf(h + h*Phi, 360.0)
    return ColorFromHSV(h, s, v)
}
