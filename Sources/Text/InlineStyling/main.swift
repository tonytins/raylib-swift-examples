/*******************************************************************************************
*
*   raylib [text] example - inline styling
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by Wagner Barongello (@SultansOfCode) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Wagner Barongello (@SultansOfCode) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_inline_styling.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// The functions below walk the text's bytes as C does, so they compare bytes with ASCII
// characters. This turns a character like "[" into the CChar it's stored as.
func ascii(_ character: Unicode.Scalar) -> CChar { CChar(character.value) }

func isHexDigit(_ byte: CChar) -> Bool {
    ((byte >= ascii("0")) && (byte <= ascii("9"))) ||
    ((byte >= ascii("A")) && (byte <= ascii("F"))) ||
    ((byte >= ascii("a")) && (byte <= ascii("f")))
}

// Draw text using inline styling
// PARAM: color is the default text color, background color is BLANK by default
// NOTE: Using input color as the base alpha multiplied to inline styles
func DrawTextStyled(_ font: Font, _ text: String, _ position: Vector2, _ fontSize: Float, _ spacing: Float, _ color: Color) {
    // Text inline styling strategy used: [ ] delimiters for format
    // - Define foreground color:      [cRRGGBBAA]
    // - Define background color:      [bRRGGBBAA]
    // - Reset formating:              [r]
    // Example: [bAA00AAFF][cFF0000FF]red text on gray background[r] normal text

    let font = (font.texture.id == 0) ? GetFontDefault() : font

    let bytes = Array(text.utf8CString)  // Ends with a terminator, as C's string does
    let textLen = bytes.count - 1

    var colFront = color
    var colBack = Color.blank
    let backRecPadding: Float = 4  // Background rectangle padding

    var textOffsetY: Float = 0.0
    var textOffsetX: Float = 0.0
    let textLineSpacing: Float = 0.0
    let scaleFactor = fontSize/Float(font.baseSize)

    var i = 0
    while i < textLen {
        var codepointByteCount: Int32 = 0
        let codepoint = Int(bytes.withUnsafeBufferPointer { GetCodepointNext($0.baseAddress! + i, &codepointByteCount) })

        if codepoint == Int(ascii("\n")) {
            textOffsetY += (fontSize + textLineSpacing)
            textOffsetX = 0.0
        } else {
            if codepoint == Int(ascii("[")) {  // Process pipe styling
                if ((i + 2) < textLen) && (bytes[i + 1] == ascii("r")) && (bytes[i + 2] == ascii("]")) {  // Reset styling
                    colFront = color
                    colBack = .blank

                    i += 3     // Skip "[r]"
                    continue   // Do not draw characters
                } else if ((i + 1) < textLen) && ((bytes[i + 1] == ascii("c")) || (bytes[i + 1] == ascii("b"))) {
                    i += 2     // Skip "[c" or "[b" to start parsing color

                    // Parse following color
                    var colHexCount = 0
                    while (bytes[i + colHexCount] != 0) && (bytes[i + colHexCount] != ascii("]")) && isHexDigit(bytes[i + colHexCount]) {
                        colHexCount += 1
                    }

                    // Convert hex color text into actual Color. UInt32(_:radix:) stands in for
                    // strtoul(), and like it gives 0 for no digits.
                    let colHexText = String(decoding: bytes[i..<(i + colHexCount)].map { UInt8(bitPattern: $0) }, as: UTF8.self)
                    let colHexValue = UInt32(colHexText, radix: 16) ?? 0
                    if bytes[i - 1] == ascii("c") {
                        colFront = GetColor(colHexValue)
                        //colFront.a *= (unsigned char)(colFront.a*(float)color.a/255.0f); // TODO: Review
                    } else if bytes[i - 1] == ascii("b") {
                        colBack = GetColor(colHexValue)
                        //colBack.a *= (unsigned char)(colFront.a*(float)color.a/255.0f);
                    }

                    i += colHexCount + 1  // Skip color value retrieved and ']'
                    continue   // Do not draw characters
                }
            }

            let index = GetGlyphIndex(font, codepoint)
            var increaseX: Float = 0.0

            if font.glyphs[index].advanceX == 0 { increaseX = (font.recs[index].width*scaleFactor + spacing) }
            else { increaseX += (Float(font.glyphs[index].advanceX)*scaleFactor + spacing) }

            // Draw background rectangle color (if required)
            if colBack.a > 0 { DrawRectangleRec(Rectangle(x: position.x + textOffsetX, y: position.y + textOffsetY - backRecPadding, width: increaseX, height: fontSize + 2*backRecPadding), colBack) }

            if (codepoint != Int(ascii(" "))) && (codepoint != Int(ascii("\t"))) {
                DrawTextCodepoint(font, codepoint, Vector2(x: position.x + textOffsetX, y: position.y + textOffsetY), fontSize, colFront)
            }

            textOffsetX += increaseX
        }

        i += Int(codepointByteCount)
    }
}

// Measure inline styled text
// NOTE: Measuring styled text requires skipping styling data
// WARNING: Not considering line breaks
func MeasureTextStyled(_ font: Font, _ text: String, _ fontSize: Float, _ spacing: Float) -> Vector2 {
    var textSize = Vector2()

    if (font.texture.id == 0) || text.isEmpty { return textSize }  // Security check

    let bytes = Array(text.utf8CString)  // Ends with a terminator, as C's string does
    let textLen = bytes.count - 1  // Get size in bytes of text
    //float textLineSpacing = fontSize*1.5f; // Not used...

    var textWidth: Float = 0.0
    let textHeight = fontSize
    let scaleFactor = fontSize/Float(font.baseSize)

    var validCodepointCounter = 0

    var i = 0
    while i < textLen {
        var codepointByteCount: Int32 = 0
        let codepoint = Int(bytes.withUnsafeBufferPointer { GetCodepointNext($0.baseAddress! + i, &codepointByteCount) })

        if codepoint == Int(ascii("[")) {  // Ignore pipe inline styling
            if ((i + 2) < textLen) && (bytes[i + 1] == ascii("r")) && (bytes[i + 2] == ascii("]")) {  // Reset styling
                i += 3     // Skip "[r]"
                continue   // Do not measure characters
            } else if ((i + 1) < textLen) && ((bytes[i + 1] == ascii("c")) || (bytes[i + 1] == ascii("b"))) {
                i += 2     // Skip "[c" or "[b" to start parsing color

                var colHexCount = 0
                while (bytes[i + colHexCount] != 0) && (bytes[i + colHexCount] != ascii("]")) && isHexDigit(bytes[i + colHexCount]) {
                    colHexCount += 1
                }

                i += colHexCount + 1  // Skip color value retrieved and ']'
                continue   // Do not measure characters
            }
        }

        if codepoint != Int(ascii("\n")) {
            let index = GetGlyphIndex(font, codepoint)

            if font.glyphs[index].advanceX > 0 { textWidth += Float(font.glyphs[index].advanceX) }
            else { textWidth += (font.recs[index].width + Float(font.glyphs[index].offsetX)) }

            validCodepointCounter += 1
        }

        // C only steps past characters it measures, so a line break or a "[" that doesn't
        // start a style would loop forever. This steps past every character.
        i += Int(codepointByteCount)
    }

    textSize.x = textWidth*scaleFactor + Float(validCodepointCounter - 1)*spacing
    textSize.y = textHeight

    return textSize
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - inline styling")

var textSize = Vector2()   // Measure text box for provided font and text
var colRandom = Color.red  // Random color used on text
var frameCounter = 0       // Used to generate a new random color every certain frames

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    frameCounter += 1

    if (frameCounter%20) == 0 {
        colRandom.r = UInt8(GetRandomValue(0, 255))
        colRandom.g = UInt8(GetRandomValue(0, 255))
        colRandom.b = UInt8(GetRandomValue(0, 255))
        colRandom.a = 255
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Text inline styling strategy used: [ ] delimiters for format
        // - Define foreground color:      [cRRGGBBAA]
        // - Define background color:      [bRRGGBBAA]
        // - Reset formating:              [r]
        // Colors defined with [cRRGGBBAA] or [bRRGGBBAA] are multiplied by the base color alpha
        // This allows global transparency control while keeping per-section styling (ex. text fade effects)
        // Example: [bAA00AAFF][cFF0000FF]red text on gray background[r] normal text

        DrawTextStyled(GetFontDefault(), "This changes the [cFF0000FF]foreground color[r] of provided text!!!",
            Vector2(x: 100, y: 80), 20.0, 2.0, .black)

        DrawTextStyled(GetFontDefault(), "This changes the [bFF00FFFF]background color[r] of provided text!!!",
            Vector2(x: 100, y: 120), 20.0, 2.0, .black)

        DrawTextStyled(GetFontDefault(), "This changes the [c00ff00ff][bff0000ff]foreground and background colors[r]!!!",
            Vector2(x: 100, y: 160), 20.0, 2.0, .black)

        DrawTextStyled(GetFontDefault(), "This changes the [c00ff00ff]alpha[r] relative [cffffffff][b000000ff]from source[r] [cff000088]color[r]!!!",
            Vector2(x: 100, y: 200), 20.0, 2.0, Color(r: 0, g: 0, b: 0, a: 100))

        // %02x reads a C unsigned int, so each channel is widened first
        let text = TextFormat("Let's be [c%02x%02x%02xFF]CREATIVE[r] !!!", UInt32(colRandom.r), UInt32(colRandom.g), UInt32(colRandom.b))
        DrawTextStyled(GetFontDefault(), text, Vector2(x: 100, y: 240), 40.0, 2.0, .black)

        textSize = MeasureTextStyled(GetFontDefault(), text, 40.0, 2.0)
        DrawRectangleLines(100, 240, Int(textSize.x), Int(textSize.y), .green)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
