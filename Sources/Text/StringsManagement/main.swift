/*******************************************************************************************
*
*   raylib [text] example - strings management
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by David Buzatto (@davidbuzatto) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 David Buzatto (@davidbuzatto)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/text/text_strings_management.c.
*   Altered from the original: translated from C to Swift; the grabbed text particle is
*   found by its grabbed flag instead of a pointer, and slicing by a character that
*   starts the text no longer places a particle at NaN.
*
********************************************************************************************/

import Raylib

let MAX_TEXT_PARTICLES = 100
let FONT_SIZE = 30

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// C stores the text in a char[100]; a Swift String has no fixed size, so MAX_TEXT_LENGTH
// goes away and gluing long texts can't overflow it.
struct TextParticle {
    var text = ""
    var rect = Rectangle()  // Boundary
    var vel = Vector2()  // Velocity
    var ppos = Vector2()  // Previous position
    var padding: Float = 0
    var borderWidth: Float = 0
    var friction: Float = 0
    var elasticity: Float = 0
    var color = Color()
    var grabbed = false
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [text] example - strings management")

// C keeps a fixed array of MAX_TEXT_PARTICLES plus a particleCount; the Swift array's
// count does both jobs.
var textParticles: [TextParticle] = []
var pressOffset = Vector2()

PrepareFirstTextParticle("raylib => fun videogames programming!", &textParticles)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//---------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let delta = GetFrameTime()
    let mousePos = GetMousePosition()

    // Checks if a text particle was grabbed
    if IsMouseButtonPressed(.left) {
        for i in textParticles.indices.reversed() {
            pressOffset.x = mousePos.x - textParticles[i].rect.x
            pressOffset.y = mousePos.y - textParticles[i].rect.y
            if CheckCollisionPointRec(mousePos, textParticles[i].rect) {
                textParticles[i].grabbed = true
                break
            }
        }
    }

    // Releases any text particle the was grabbed
    // C clears the one its grabbedTextParticle pointer names. Slicing another particle while
    // dragging moves the grabbed one to a different slot, so the pointer misses it and the
    // particle stays stuck to the mouse. Clearing every flag avoids that.
    if IsMouseButtonReleased(.left) {
        for i in textParticles.indices { textParticles[i].grabbed = false }
    }

    // Slice os shatter a text particle
    if IsMouseButtonPressed(.right) {
        for i in textParticles.indices.reversed() {
            if CheckCollisionPointRec(mousePos, textParticles[i].rect) {
                if IsKeyDown(.leftShift) {
                    ShatterTextParticle(i, &textParticles)
                } else {
                    SliceTextParticle(i, textParticles[i].text.utf8.count/2, &textParticles)
                }
                break
            }
        }
    }

    // Shake text particles
    if IsMouseButtonPressed(.middle) {
        for i in textParticles.indices {
            if !textParticles[i].grabbed { textParticles[i].vel = Vector2(x: Float(GetRandomValue(-2000, 2000)), y: Float(GetRandomValue(-2000, 2000))) }
        }
    }

    // Reset using TextTo* functions
    // They return raylib's own static buffer, which is never NULL, so the unwraps are safe.
    if IsKeyPressed(.one) { PrepareFirstTextParticle("raylib => fun videogames programming!", &textParticles) }
    if IsKeyPressed(.two) { PrepareFirstTextParticle(String(cString: TextToUpper("raylib => fun videogames programming!")!), &textParticles) }
    if IsKeyPressed(.three) { PrepareFirstTextParticle(String(cString: TextToLower("raylib => fun videogames programming!")!), &textParticles) }
    if IsKeyPressed(.four) { PrepareFirstTextParticle(String(cString: TextToPascal("raylib_fun_videogames_programming")!), &textParticles) }
    if IsKeyPressed(.five) { PrepareFirstTextParticle(String(cString: TextToSnake("RaylibFunVideogamesProgramming")!), &textParticles) }
    if IsKeyPressed(.six) { PrepareFirstTextParticle(String(cString: TextToCamel("raylib_fun_videogames_programming")!), &textParticles) }

    // Slice by char pressed only when we have one text particle
    if let charPressed = GetCharPressed(), ("A"..."z").contains(charPressed), textParticles.count == 1 {
        SliceTextParticleByChar(0, Character(charPressed), &textParticles)
    }

    // Updates each text particle state
    // Gluing changes the array while it's walked, so the loops read the count each time
    var i = 0
    while i < textParticles.count {
        // The text particle is not grabbed
        if !textParticles[i].grabbed {
            // text particle repositioning using the velocity
            textParticles[i].rect.x += textParticles[i].vel.x*delta
            textParticles[i].rect.y += textParticles[i].vel.y*delta

            // Does the text particle hit the screen right boundary?
            if (textParticles[i].rect.x + textParticles[i].rect.width) >= Float(screenWidth) {
                textParticles[i].rect.x = Float(screenWidth) - textParticles[i].rect.width  // Text particle repositioning
                textParticles[i].vel.x = -textParticles[i].vel.x*textParticles[i].elasticity  // Elasticity makes the text particle lose 10% of its velocity on hit
            }
            // Does the text particle hit the screen left boundary?
            else if textParticles[i].rect.x <= 0 {
                textParticles[i].rect.x = 0.0
                textParticles[i].vel.x = -textParticles[i].vel.x*textParticles[i].elasticity
            }

            // The same for y axis
            if (textParticles[i].rect.y + textParticles[i].rect.height) >= Float(screenHeight) {
                textParticles[i].rect.y = Float(screenHeight) - textParticles[i].rect.height
                textParticles[i].vel.y = -textParticles[i].vel.y*textParticles[i].elasticity
            } else if textParticles[i].rect.y <= 0 {
                textParticles[i].rect.y = 0.0
                textParticles[i].vel.y = -textParticles[i].vel.y*textParticles[i].elasticity
            }

            // Friction makes the text particle lose 1% of its velocity each frame
            textParticles[i].vel.x = textParticles[i].vel.x*textParticles[i].friction
            textParticles[i].vel.y = textParticles[i].vel.y*textParticles[i].friction
        } else {
            // Text particle repositioning using the mouse position
            textParticles[i].rect.x = mousePos.x - pressOffset.x
            textParticles[i].rect.y = mousePos.y - pressOffset.y

            // While the text particle is grabbed, recalculates its velocity
            textParticles[i].vel.x = (textParticles[i].rect.x - textParticles[i].ppos.x)/delta
            textParticles[i].vel.y = (textParticles[i].rect.y - textParticles[i].ppos.y)/delta
            textParticles[i].ppos.x = textParticles[i].rect.x
            textParticles[i].ppos.y = textParticles[i].rect.y

            // Glue text particles when dragging and pressing left ctrl
            if IsKeyDown(.leftControl) {
                var j = 0
                while j < textParticles.count {
                    // After a glue, the glued particle at the end is the grabbed one
                    if let grabbed = textParticles.firstIndex(where: { $0.grabbed }), j != grabbed {
                        if CheckCollisionRecs(textParticles[grabbed].rect, textParticles[j].rect) {
                            GlueTextParticles(grabbed, j, &textParticles)
                        }
                    }
                    j += 1
                }
            }
        }
        i += 1
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        for tp in textParticles {
            DrawRectangleRec(Rectangle(x: tp.rect.x - tp.borderWidth, y: tp.rect.y - tp.borderWidth, width: tp.rect.width + tp.borderWidth*2, height: tp.rect.height + tp.borderWidth*2), .black)
            DrawRectangleRec(tp.rect, tp.color)
            DrawText(tp.text, Int(tp.rect.x + tp.padding), Int(tp.rect.y + tp.padding), FONT_SIZE, .black)
        }

        DrawText("grab a text particle by pressing with the mouse and throw it by releasing", 10, 10, 10, .darkGray)
        DrawText("slice a text particle by pressing it with the mouse right button", 10, 30, 10, .darkGray)
        DrawText("shatter a text particle keeping left shift pressed and pressing it with the mouse right button", 10, 50, 10, .darkGray)
        DrawText("glue text particles by grabbing than and keeping left control pressed", 10, 70, 10, .darkGray)
        DrawText("1 to 6 to reset", 10, 90, 10, .darkGray)
        DrawText("when you have only one text particle, you can slice it by pressing a char", 10, 110, 10, .darkGray)
        DrawText("TEXT PARTICLE COUNT: \(textParticles.count)", 10, GetScreenHeight() - 30, 20, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// C passes a TextParticle pointer plus the array and its count; the Swift functions take
// the particle's index and the array.
func PrepareFirstTextParticle(_ text: String, _ tps: inout [TextParticle]) {
    tps = [CreateTextParticle(
        text,
        Float(GetScreenWidth())/2.0,
        Float(GetScreenHeight())/2.0,
        .rayWhite
    )]
}

func CreateTextParticle(_ text: String, _ x: Float, _ y: Float, _ color: Color) -> TextParticle {
    var tp = TextParticle(
        text: text,
        rect: Rectangle(x: x, y: y, width: 30, height: 30),
        vel: Vector2(x: Float(GetRandomValue(-200, 200)), y: Float(GetRandomValue(-200, 200))),
        ppos: Vector2(),
        padding: 5.0,
        borderWidth: 5.0,
        friction: 0.99,
        elasticity: 0.9,
        color: color,
        grabbed: false
    )

    tp.rect.width = Float(MeasureText(tp.text, FONT_SIZE)) + tp.padding*2
    tp.rect.height = Float(FONT_SIZE) + tp.padding*2
    return tp
}

// C builds each random color inline as a compound literal
func GetRandomColor() -> Color {
    Color(r: UInt8(GetRandomValue(0, 255)), g: UInt8(GetRandomValue(0, 255)), b: UInt8(GetRandomValue(0, 255)), a: 255)
}

func SliceTextParticle(_ particlePos: Int, _ sliceLength: Int, _ tps: inout [TextParticle]) {
    let tp = tps[particlePos]
    let chars = Array(tp.text)
    let length = chars.count

    if (length > 1) && ((tps.count + length) < MAX_TEXT_PARTICLES) {
        for i in stride(from: 0, to: length, by: sliceLength) {
            // TextSubtext() stops at the end of the text, so the last slice can be shorter
            let text = String(chars[i..<min(i + sliceLength, length)])
            tps.append(CreateTextParticle(
                text,
                tp.rect.x + Float(i)*tp.rect.width/Float(length),
                tp.rect.y,
                GetRandomColor()
            ))
        }
        tps.remove(at: particlePos)
    }
}

func SliceTextParticleByChar(_ particlePos: Int, _ charToSlice: Character, _ tps: inout [TextParticle]) {
    let tp = tps[particlePos]
    // TextSplit() keeps empty tokens, such as the one before a leading separator
    let tokens = tp.text.split(separator: charToSlice, omittingEmptySubsequences: false)

    if tokens.count > 1 {
        for ch in tp.text where ch == charToSlice {
            tps.append(CreateTextParticle(
                String(charToSlice),
                tp.rect.x,
                tp.rect.y,
                GetRandomColor()
            ))
        }
        for (i, token) in tokens.enumerated() {
            // C divides by the token's length, which is 0 for an empty token: the first one
            // then lands at 0/0, NaN, and converting that to Int for drawing would trap
            // in Swift. max(…, 1) keeps the C placement for every other token.
            let tokenLength = max(token.count, 1)
            tps.append(CreateTextParticle(
                String(token),
                tp.rect.x + Float(i)*tp.rect.width/Float(tokenLength),
                tp.rect.y,
                GetRandomColor()
            ))
        }
        tps.remove(at: particlePos)
    }
}

func ShatterTextParticle(_ particlePos: Int, _ tps: inout [TextParticle]) {
    SliceTextParticle(particlePos, 1, &tps)
}

func GlueTextParticles(_ grabbed: Int, _ target: Int, _ tps: inout [TextParticle]) {
    var tp = CreateTextParticle(
        tps[grabbed].text + tps[target].text,
        tps[grabbed].rect.x,
        tps[grabbed].rect.y,
        .rayWhite
    )
    tp.grabbed = true
    tps.append(tp)
    tps[grabbed].grabbed = false
    // Remove the later one first, so the earlier index still points at the right particle
    tps.remove(at: max(grabbed, target))
    tps.remove(at: min(grabbed, target))
}
