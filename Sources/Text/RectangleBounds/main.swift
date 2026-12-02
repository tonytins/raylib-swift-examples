/*******************************************************************************************
*
*   raylib [text] example - rectangle bounds
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 4.0
*
*   Example contributed by Vlad Adrian (@demizdor) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2018-2025 Vlad Adrian (@demizdor) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_rectangle_bounds.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Draw text using font inside rectangle limits
func DrawTextBoxed(_ font: Font, _ text: String, _ rec: Rectangle, _ fontSize: Float, _ spacing: Float, _ wordWrap: Bool, _ tint: Color) {
    DrawTextBoxedSelectable(font, text, rec, fontSize, spacing, wordWrap, tint, 0, 0, .white, .white)
}

// Draw text using font inside rectangle limits with support for text selection
func DrawTextBoxedSelectable(_ font: Font, _ text: String, _ rec: Rectangle, _ fontSize: Float, _ spacing: Float, _ wordWrap: Bool, _ tint: Color, _ selectStart: Int, _ selectLength: Int, _ selectTint: Color, _ selectBackTint: Color) {
    // C walks the text's bytes and jumps back to the start of a line when it switches states,
    // so this walks the same UTF-8 bytes, with GetCodepoint() reading one character at a time.
    let bytes = Array(text.utf8CString)
    let length = bytes.count - 1  // Total length in bytes of the text, without the C string's terminator

    let space = Int(UInt8(ascii: " ")), tab = Int(UInt8(ascii: "\t")), newline = Int(UInt8(ascii: "\n"))

    var textOffsetY: Float = 0    // Offset between lines (on line break '\n')
    var textOffsetX: Float = 0.0  // Offset X to next character to draw

    let scaleFactor = fontSize/Float(font.baseSize)  // Character rectangle scaling factor
    let lineHeight = (Float(font.baseSize) + Float(font.baseSize)/2)*scaleFactor

    // Word/character wrapping mechanism variables. C keeps an int state (MEASURE_STATE or
    // DRAW_STATE) and flips it with !; a Bool does the same here.
    var measuring = wordWrap

    var selectStart = selectStart  // Moved along as lines wrap, like C's parameter
    var startLine = -1  // Index where to begin drawing (where a line begins)
    var endLine = -1    // Index where to stop drawing (where a line ends)
    var lastk = -1      // Holds last value of the character position

    var i = 0, k = 0
    while i < length {
        // Get next codepoint from byte string and glyph index in font
        var codepointByteCount: Int32 = 0
        let codepoint = Int(bytes.withUnsafeBufferPointer { GetCodepoint($0.baseAddress! + i, &codepointByteCount) })
        let index = GetGlyphIndex(font, codepoint)

        // NOTE: Normally we exit the decoding sequence as soon as a bad byte is found (and return 0x3f)
        // but we need to draw all of the bad bytes using the '?' symbol moving one byte
        if codepoint == 0x3f { codepointByteCount = 1 }
        i += Int(codepointByteCount) - 1

        var glyphWidth: Float = 0
        if codepoint != newline {
            glyphWidth = (font.glyphs[index].advanceX == 0) ? font.recs[index].width*scaleFactor : Float(font.glyphs[index].advanceX)*scaleFactor

            if i + 1 < length { glyphWidth = glyphWidth + spacing }
        }

        // NOTE: When wordWrap is ON we first measure how much of the text we can draw before going outside of the rec container
        // We store this info in startLine and endLine, then we change states, draw the text between those two variables
        // and change states again and again recursively until the end of the text (or until we get outside of the container)
        // When wordWrap is OFF we don't need the measure state so we go to the drawing state immediately
        // and begin drawing on the next line before we can get outside the container
        if measuring {
            // TODO: There are multiple types of spaces in UNICODE, maybe it's a good idea to add support for more
            // Ref: http://jkorpela.fi/chars/spaces.html
            if (codepoint == space) || (codepoint == tab) || (codepoint == newline) { endLine = i }

            if (textOffsetX + glyphWidth) > rec.width {
                endLine = (endLine < 1) ? i : endLine
                if i == endLine { endLine -= Int(codepointByteCount) }
                if (startLine + Int(codepointByteCount)) == endLine { endLine = i - Int(codepointByteCount) }

                measuring.toggle()
            } else if (i + 1) == length {
                endLine = i
                measuring.toggle()
            } else if codepoint == newline { measuring.toggle() }

            if !measuring {
                textOffsetX = 0
                i = startLine
                glyphWidth = 0

                // Save character position when we switch states
                let tmp = lastk
                lastk = k - 1
                k = tmp
            }
        } else {
            if codepoint == newline {
                if !wordWrap {
                    textOffsetY += lineHeight
                    textOffsetX = 0
                }
            } else {
                if !wordWrap && ((textOffsetX + glyphWidth) > rec.width) {
                    textOffsetY += lineHeight
                    textOffsetX = 0
                }

                // When text overflows rectangle height limit, just stop drawing
                if (textOffsetY + Float(font.baseSize)*scaleFactor) > rec.height { break }

                // Draw selection background
                var isGlyphSelected = false
                if (selectStart >= 0) && (k >= selectStart) && (k < (selectStart + selectLength)) {
                    DrawRectangleRec(Rectangle(x: rec.x + textOffsetX - 1, y: rec.y + textOffsetY, width: glyphWidth, height: Float(font.baseSize)*scaleFactor), selectBackTint)
                    isGlyphSelected = true
                }

                // Draw current character glyph
                if (codepoint != space) && (codepoint != tab) {
                    DrawTextCodepoint(font, codepoint, Vector2(x: rec.x + textOffsetX, y: rec.y + textOffsetY), fontSize, isGlyphSelected ? selectTint : tint)
                }
            }

            if wordWrap && (i == endLine) {
                textOffsetY += lineHeight
                textOffsetX = 0
                startLine = endLine
                endLine = -1
                glyphWidth = 0
                selectStart += lastk - k
                k = lastk

                measuring.toggle()
            }
        }

        if (textOffsetX != 0) || (codepoint != space) { textOffsetX += glyphWidth }  // avoid leading spaces

        // C's for loop steps both counters at the end of each pass
        i += 1
        k += 1
    }
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - rectangle bounds")

// A backslash at the end of a line joins it to the next, as in C's string.
let text = """
    Text cannot escape\tthis container\t...word wrap also works when active so here's \
    a long text for testing.\n\nLorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod \
    tempor incididunt ut labore et dolore magna aliqua. Nec ullamcorper sit amet risus nullam eget felis eget.
    """

var resizing = false
var wordWrap = true

var container = Rectangle(x: 25.0, y: 25.0, width: Float(screenWidth) - 50.0, height: Float(screenHeight) - 250.0)
var resizer = Rectangle(x: container.x + container.width - 17, y: container.y + container.height - 17, width: 14, height: 14)

// Minimum width and heigh for the container rectangle
let minWidth: Float = 60
let minHeight: Float = 60
let maxWidth = Float(screenWidth) - 50.0
let maxHeight = Float(screenHeight) - 160.0

var lastMouse = Vector2(x: 0.0, y: 0.0)  // Stores last mouse coordinates
var borderColor = Color.maroon            // Container border color
let font = GetFontDefault()               // Get default system font

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.space) { wordWrap = !wordWrap }

    let mouse = GetMousePosition()

    // Check if the mouse is inside the container and toggle border color
    if CheckCollisionPointRec(mouse, container) { borderColor = Fade(.maroon, 0.4) }
    else if !resizing { borderColor = .maroon }

    // Container resizing logic
    if resizing {
        if IsMouseButtonReleased(.left) { resizing = false }

        let width = container.width + (mouse.x - lastMouse.x)
        container.width = (width > minWidth) ? ((width < maxWidth) ? width : maxWidth) : minWidth

        let height = container.height + (mouse.y - lastMouse.y)
        container.height = (height > minHeight) ? ((height < maxHeight) ? height : maxHeight) : minHeight
    } else {
        // Check if we're resizing
        if IsMouseButtonDown(.left) && CheckCollisionPointRec(mouse, resizer) { resizing = true }
    }

    // Move resizer rectangle properly
    resizer.x = container.x + container.width - 17
    resizer.y = container.y + container.height - 17

    lastMouse = mouse  // Update mouse
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawRectangleLinesEx(container, 3, borderColor)  // Draw container border

        // Draw text in container (add some padding)
        DrawTextBoxed(font, text, Rectangle(x: container.x + 4, y: container.y + 4, width: container.width - 4, height: container.height - 4), 20.0, 2.0, wordWrap, .gray)

        DrawRectangleRec(resizer, borderColor)  // Draw the resize box

        // Draw bottom info
        DrawRectangle(0, screenHeight - 54, screenWidth, 54, .gray)
        DrawRectangleRec(Rectangle(x: 382.0, y: Float(screenHeight) - 34.0, width: 12.0, height: 12.0), .maroon)

        DrawText("Word Wrap: ", 313, screenHeight - 115, 20, .black)
        if wordWrap { DrawText("ON", 447, screenHeight - 115, 20, .red) }
        else { DrawText("OFF", 447, screenHeight - 115, 20, .black) }

        DrawText("Press [SPACE] to toggle word wrap", 218, screenHeight - 86, 20, .gray)

        DrawText("Click hold & drag the    to resize the container", 155, screenHeight - 38, 20, .rayWhite)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
