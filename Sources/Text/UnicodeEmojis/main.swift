/*******************************************************************************************
*
*   raylib [text] example - unicode emojis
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
*   Copyright (c) 2019-2025 Vlad Adrian (@demizdor) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_unicode_emojis.c.
*   Altered from the original: translated from C to Swift; resources are found through the
*   example's SwiftPM bundle instead of the working directory; the hex-escaped strings are
*   written out as text, and emojis are an array instead of one string of byte offsets.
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

let EMOJI_PER_WIDTH = 8
let EMOJI_PER_HEIGHT = 4

//----------------------------------------------------------------------------------
// Global Variables Definition
//----------------------------------------------------------------------------------
// Arrays that holds the random emojis
struct Emoji {
    var index = 0  // Index inside `emojiCodepoints`
    var message = 0  // Message index
    var color = Color()  // Emoji color
}
var emoji = Array(repeating: Emoji(), count: EMOJI_PER_WIDTH*EMOJI_PER_HEIGHT)

var hovered = -1
var selected = -1

// The 180 emojis present in fontEmoji. C keeps them in one string, each 4 bytes and a
// '\0', and stores a byte offset (index*5); here each is an array element.
let emojiCodepoints = [
    "🌀", "😀", "😂", "🤣", "😃", "😆", "😉", "😋", "😎", "😍",
    "😘", "😗", "😙", "😚", "🙂", "🤗", "🤩", "🤔", "🤨", "😐",
    "😑", "😶", "🙄", "😏", "😣", "😥", "😮", "🤐", "😯", "😪",
    "😫", "😴", "😌", "😛", "😝", "🤤", "😒", "😕", "🙃", "🤑",
    "😲", "🙁", "😖", "😞", "😟", "😤", "😢", "😭", "😦", "😩",
    "🤯", "😬", "😰", "😱", "😳", "🤪", "😵", "😡", "😠", "🤬",
    "😷", "🤒", "🤕", "🤢", "🤮", "🤧", "😇", "🤠", "🤫", "🤭",
    "🧐", "🤓", "😈", "👿", "👹", "👺", "💀", "👻", "👽", "👾",
    "🤖", "💩", "😺", "😸", "😹", "😻", "😽", "🙀", "😿", "🌾",
    "🌿", "🍀", "🍃", "🍇", "🍓", "🥝", "🍅", "🥥", "🥑", "🍆",
    "🥔", "🥕", "🌽", "🌶", "🥒", "🥦", "🍄", "🥜", "🌰", "🍞",
    "🥐", "🥖", "🥨", "🥞", "🧀", "🍖", "🍗", "🥩", "🥓", "🍔",
    "🍟", "🍕", "🌭", "🥪", "🌮", "🌯", "🥙", "🥚", "🍳", "🥘",
    "🍲", "🥣", "🥗", "🍿", "🥫", "🍱", "🍘", "🍝", "🍠", "🍢",
    "🍥", "🍡", "🥟", "🥡", "🍦", "🍪", "🎂", "🍰", "🥧", "🍫",
    "🍯", "🍼", "🥛", "🍵", "🍶", "🍾", "🍷", "🍻", "🥂", "🥃",
    "🥤", "🥢", "👁", "👅", "👄", "💋", "💘", "💓", "💗", "💙",
    "💛", "🧡", "💜", "🖤", "💝", "💟", "💌", "💤", "💢", "💣",
]

// Array containing all of the emojis messages. C writes the text as hex-escaped UTF-8 bytes.
let messages: [(text: String, language: String)] = [
    ("Falsches Üben von Xylophonmusik quält jeden größeren Zwerg", "German"),
    ("Beiß nicht in die Hand, die dich füttert.", "German"),
    ("Außerordentliche Übel erfordern außerordentliche Mittel.", "German"),
    ("Կրնամ ապակի ուտել և ինծի անհանգիստ չըներ", "Armenian"),
    ("Երբ որ կացինը եկաւ անտառ, ծառերը ասացին... «Կոտը մերոնցից է:»", "Armenian"),
    ("Գառը՝ գարնան, ձիւնը՝ ձմռան", "Armenian"),
    ("Jeżu klątw, spłódź Finom część gry hańb!", "Polish"),
    ("Dobrymi chęciami jest piekło wybrukowane.", "Polish"),
    ("Îți mulțumesc că ai ales raylib.\nȘi sper să ai o zi bună!", "Romanian"),
    ("Эх, чужак, общий съём цен шляп (юфть) вдрызг!", "Russian"),
    ("Я люблю raylib!", "Russian"),
    ("Молчи, скрывайся и таи\nИ чувства и мечты свои –\nПускай в душевной глубине\nИ всходят и зайдут оне\nКак звезды ясные в ночи-\nЛюбуйся ими – и молчи.", "Russian"),
    ("Voix ambiguë d’un cœur qui au zéphyr préfère les jattes de kiwi", "French"),
    ("Benjamín pidió una bebida de kiwi y fresa; Noé, sin vergüenza, la más exquisita champaña del menú.", "Spanish"),
    ("Ταχίστη αλώπηξ βαφής ψημένη γη, δρασκελίζει υπέρ νωθρού κυνός", "Greek"),
    ("Η καλύτερη άμυνα είναι η επίθεση.", "Greek"),
    ("Χρόνια και ζαμάνια!", "Greek"),
    ("Πώς τα πας σήμερα;", "Greek"),
    ("我能吞下玻璃而不伤身体。", "Chinese"),
    ("你吃了吗？", "Chinese"),
    ("不作不死。", "Chinese"),
    ("最近好吗？", "Chinese"),
    ("塞翁失马，焉知非福。", "Chinese"),
    ("千军易得, 一将难求", "Chinese"),
    ("万事开头难。", "Chinese"),
    ("风无常顺，兵无常胜。", "Chinese"),
    ("活到老，学到老。", "Chinese"),
    ("一言既出，驷马难追。", "Chinese"),
    ("路遥知马力，日久见人心", "Chinese"),
    ("有理走遍天下，无理寸步难行。", "Chinese"),
    ("猿も木から落ちる", "Japanese"),
    ("亀の甲より年の功", "Japanese"),
    ("うらやまし  思ひ切る時  猫の恋", "Japanese"),
    ("虎穴に入らずんば虎子を得ず。", "Japanese"),
    ("二兎を追う者は一兎をも得ず。", "Japanese"),
    ("馬鹿は死ななきゃ治らない。", "Japanese"),
    ("枯野路に　影かさなりて　わかれけり", "Japanese"),
    ("繰り返し麦の畝縫ふ胡蝶哉", "Japanese"),
    ("아득한 바다 위에 갈매기 두엇 날아 돈다.\n너훌너훌 시를 쓴다. 모르는 나라 글자다.\n널따란 하늘 복판에 나도 같이 시를 쓴다.", "Korean"),
    ("제 눈에 안경이다", "Korean"),
    ("꿩 먹고 알 먹는다", "Korean"),
    ("로마는 하루아침에 이루어진 것이 아니다", "Korean"),
    ("고생 끝에 낙이 온다", "Korean"),
    ("개천에서 용 난다", "Korean"),
    ("안녕하세요?", "Korean"),
    ("만나서 반갑습니다", "Korean"),
    ("한국말 하실 줄 아세요?", "Korean"),
]

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags([.msaa4xHint, .vsyncHint])
InitWindow(screenWidth, screenHeight, "raylib [text] example - unicode emojis")

// Load the font resources
// NOTE: fontAsian is for asian languages,
// fontEmoji is the emojis and fontDefault is used for everything else
let fontDefault = LoadFont(resourcePath("dejavu.fnt"))  // Requires "resources/dejavu.png"
let fontAsian = LoadFont(resourcePath("noto_cjk.fnt"))  // Requires "resources/noto_cjk.png"
let fontEmoji = LoadFont(resourcePath("symbola.fnt"))  // Requires "resources/symbola.png"

var hoveredPos = Vector2(x: 0.0, y: 0.0)
var selectedPos = Vector2(x: 0.0, y: 0.0)

// Set a random set of emojis when starting up
RandomizeEmoji()

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Add a new set of emojis when SPACE is pressed
    if IsKeyPressed(.space) { RandomizeEmoji() }

    // Set the selected emoji
    if IsMouseButtonPressed(.left) && (hovered != -1) && (hovered != selected) {
        selected = hovered
        selectedPos = hoveredPos
    }

    let mouse = GetMousePosition()
    var position = Vector2(x: 28.8, y: 10.0)
    hovered = -1
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw random emojis in the background
        //------------------------------------------------------------------------------
        for i in emoji.indices {
            let txt = emojiCodepoints[emoji[i].index]
            let emojiRect = Rectangle(x: position.x, y: position.y, width: Float(fontEmoji.baseSize), height: Float(fontEmoji.baseSize))

            if !CheckCollisionPointRec(mouse, emojiRect) {
                DrawTextEx(fontEmoji, txt, position, Float(fontEmoji.baseSize), 1.0, selected == i ? emoji[i].color : Fade(.lightGray, 0.4))
            } else {
                DrawTextEx(fontEmoji, txt, position, Float(fontEmoji.baseSize), 1.0, emoji[i].color)
                hovered = i
                hoveredPos = position
            }

            if (i != 0) && (i%EMOJI_PER_WIDTH == 0) { position.y += Float(fontEmoji.baseSize) + 24.25; position.x = 28.8 }
            else { position.x += Float(fontEmoji.baseSize) + 28.8 }
        }
        //------------------------------------------------------------------------------

        // Draw the message when a emoji is selected
        //------------------------------------------------------------------------------
        if selected != -1 {
            let message = emoji[selected].message
            let horizontalPadding = 20, verticalPadding = 30
            var font = fontDefault

            // Set correct font for asian languages
            if (messages[message].language == "Chinese") ||
                (messages[message].language == "Korean") ||
                (messages[message].language == "Japanese") { font = fontAsian }

            // Calculate size for the message box (approximate the height and width)
            var sz = MeasureTextEx(font, messages[message].text, Float(font.baseSize), 1.0)
            if sz.x > 300 { sz.y *= sz.x/300; sz.x = 300 }
            else if sz.x < 160 { sz.x = 160 }

            var msgRect = Rectangle(x: selectedPos.x - 38.8, y: selectedPos.y, width: Float(2*horizontalPadding) + sz.x, height: Float(2*verticalPadding) + sz.y)
            msgRect.y -= msgRect.height

            // Coordinates for the chat bubble triangle
            var a = Vector2(x: selectedPos.x, y: msgRect.y + msgRect.height)
            var b = Vector2(x: a.x + 8, y: a.y + 10)
            var c = Vector2(x: a.x + 10, y: a.y)

            // Don't go outside the screen
            if msgRect.x < 10 { msgRect.x += 28 }
            if msgRect.y < 10 {
                msgRect.y = selectedPos.y + 84
                a.y = msgRect.y
                c.y = a.y
                b.y = a.y - 10

                // Swap values so we can actually render the triangle :(
                swap(&a, &b)
            }

            if msgRect.x + msgRect.width > Float(screenWidth) { msgRect.x -= (msgRect.x + msgRect.width) - Float(screenWidth) + 10 }

            // Draw chat bubble
            DrawRectangleRec(msgRect, emoji[selected].color)
            DrawTriangle(a, b, c, emoji[selected].color)

            // Draw the main text message
            let textRect = Rectangle(x: msgRect.x + Float(horizontalPadding)/2, y: msgRect.y + Float(verticalPadding)/2, width: msgRect.width - Float(horizontalPadding), height: msgRect.height)
            DrawTextBoxed(font, messages[message].text, textRect, Float(font.baseSize), 1.0, true, .white)

            // Draw the info text below the main message
            let size = messages[message].text.utf8.count
            let length = GetCodepointCount(messages[message].text)
            let info = "\(messages[message].language) \(length) characters \(size) bytes"
            sz = MeasureTextEx(GetFontDefault(), info, 10, 1.0)

            DrawText(info, Int(textRect.x + textRect.width - sz.x), Int(msgRect.y + msgRect.height - sz.y - 2), 10, .rayWhite)
        }
        //------------------------------------------------------------------------------

        // Draw the info text
        DrawText("These emojis have something to tell you, click each to find out!", (screenWidth - 650)/2, screenHeight - 40, 20, .gray)
        DrawText("Each emoji is a unicode character from a font, not a texture... Press [SPACEBAR] to refresh", (screenWidth - 484)/2, screenHeight - 16, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadFont(fontDefault)  // Unload font resource
UnloadFont(fontAsian)  // Unload font resource
UnloadFont(fontEmoji)  // Unload font resource

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

// Fills the emoji array with random emoji (only those emojis present in fontEmoji)
@MainActor
func RandomizeEmoji() {
    selected = -1
    hovered = selected
    let start = GetRandomValue(45, 360)

    for i in emoji.indices {
        // 0-179 emoji codepoints (from emoji char array)
        emoji[i].index = GetRandomValue(0, 179)

        // Generate a random color for this emoji
        emoji[i].color = Fade(ColorFromHSV(Float((start*(i + 1))%360), 0.6, 0.85), 0.8)

        // Set a random message for this emoji
        emoji[i].message = GetRandomValue(0, messages.count - 1)
    }
}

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

        textOffsetX += glyphWidth

        // C's for loop steps both counters at the end of each pass
        i += 1
        k += 1
    }
}
