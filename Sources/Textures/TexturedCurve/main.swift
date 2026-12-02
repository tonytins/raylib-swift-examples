/*******************************************************************************************
*
*   raylib [textures] example - textured curve
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example contributed by Jeffery Myers (@JeffM2501) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2022-2025 Jeffery Myers (@JeffM2501) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_textured_curve.c.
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

//----------------------------------------------------------------------------------
// Global Variables Definition
//----------------------------------------------------------------------------------
var texRoad = Texture()

var showCurve = false

var curveWidth: Float = 50
var curveSegments = 24

var curveStartPosition = Vector2()
var curveStartPositionTangent = Vector2()

var curveEndPosition = Vector2()
var curveEndPositionTangent = Vector2()

// C points curveSelectedPoint at one of the four positions above; Swift names the point
// instead, and MoveCurvePoint() changes the one it names
enum CurvePoint { case start, startTangent, end, endTangent }
var curveSelectedPoint: CurvePoint? = nil

@MainActor
func MoveCurvePoint(_ point: CurvePoint, by delta: Vector2) {
    switch point {
    case .start: curveStartPosition = Vector2Add(curveStartPosition, delta)
    case .startTangent: curveStartPositionTangent = Vector2Add(curveStartPositionTangent, delta)
    case .end: curveEndPosition = Vector2Add(curveEndPosition, delta)
    case .endTangent: curveEndPositionTangent = Vector2Add(curveEndPositionTangent, delta)
    }
}

//----------------------------------------------------------------------------------
// Module Functions Declaration
//----------------------------------------------------------------------------------

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags([.vsyncHint, .msaa4xHint])
InitWindow(screenWidth, screenHeight, "raylib [textures] example - textured curve")

// Load the road texture
texRoad = LoadTexture(resourcePath("road.png"))
SetTextureFilter(texRoad, .bilinear)

// Setup the curve
curveStartPosition = Vector2(x: 80, y: 100)
curveStartPositionTangent = Vector2(x: 100, y: 300)

curveEndPosition = Vector2(x: 700, y: 350)
curveEndPositionTangent = Vector2(x: 600, y: 100)

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Curve config options
    if IsKeyPressed(.space) { showCurve = !showCurve }
    if IsKeyPressed(.equal) { curveWidth += 2 }
    if IsKeyPressed(.minus) { curveWidth -= 2 }
    if curveWidth < 2 { curveWidth = 2 }

    // Update segments
    if IsKeyPressed(.left) { curveSegments -= 2 }
    if IsKeyPressed(.right) { curveSegments += 2 }

    if curveSegments < 2 { curveSegments = 2 }

    // Update curve logic
    // If the mouse is not down, we are not editing the curve so clear the selection
    if !IsMouseButtonDown(.left) { curveSelectedPoint = nil }

    // If a point was selected, move it
    if let point = curveSelectedPoint { MoveCurvePoint(point, by: GetMouseDelta()) }

    // The mouse is down, and nothing was selected, so see if anything was picked
    let mouse: Vector2 = GetMousePosition()
    if CheckCollisionPointCircle(mouse, curveStartPosition, 6) { curveSelectedPoint = .start }
    else if CheckCollisionPointCircle(mouse, curveStartPositionTangent, 6) { curveSelectedPoint = .startTangent }
    else if CheckCollisionPointCircle(mouse, curveEndPosition, 6) { curveSelectedPoint = .end }
    else if CheckCollisionPointCircle(mouse, curveEndPositionTangent, 6) { curveSelectedPoint = .endTangent }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawTexturedCurve()  // Draw a textured Spline Cubic Bezier

        // Draw spline for reference
        // NOTE: C passes the points in this order, but the function takes (start, start control,
        // end control, end), so this curve doesn't follow the road. The port keeps C's order
        if showCurve { DrawSplineSegmentBezierCubic(curveStartPosition, curveEndPosition, curveStartPositionTangent, curveEndPositionTangent, 2, .blue) }

        // Draw the various control points and highlight where the mouse is
        DrawLineV(curveStartPosition, curveStartPositionTangent, .skyBlue)
        DrawLineV(curveStartPositionTangent, curveEndPositionTangent, Fade(.lightGray, 0.4))
        DrawLineV(curveEndPosition, curveEndPositionTangent, .purple)

        if CheckCollisionPointCircle(mouse, curveStartPosition, 6) { DrawCircleV(curveStartPosition, 7, .yellow) }
        DrawCircleV(curveStartPosition, 5, .red)

        if CheckCollisionPointCircle(mouse, curveStartPositionTangent, 6) { DrawCircleV(curveStartPositionTangent, 7, .yellow) }
        DrawCircleV(curveStartPositionTangent, 5, .maroon)

        if CheckCollisionPointCircle(mouse, curveEndPosition, 6) { DrawCircleV(curveEndPosition, 7, .yellow) }
        DrawCircleV(curveEndPosition, 5, .green)

        if CheckCollisionPointCircle(mouse, curveEndPositionTangent, 6) { DrawCircleV(curveEndPositionTangent, 7, .yellow) }
        DrawCircleV(curveEndPositionTangent, 5, .darkGreen)

        // Draw usage info
        DrawText("Drag points to move curve, press SPACE to show/hide base curve", 10, 10, 10, .darkGray)
        DrawText(TextFormat("Curve width: %2.0f (Use + and - to adjust)", curveWidth), 10, 30, 10, .darkGray)
        DrawText("Curve segments: \(curveSegments) (Use LEFT and RIGHT to adjust)", 10, 50, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texRoad)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Draw textured curve using Spline Cubic Bezier
@MainActor
func DrawTexturedCurve() {
    let step: Float = 1.0/Float(curveSegments)

    var previous: Vector2 = curveStartPosition
    var previousTangent = Vector2()
    var previousV: Float = 0

    // We can't compute a tangent for the first point, so we need to reuse the tangent from the first segment
    var tangentSet = false

    var current = Vector2()
    var t: Float = 0.0

    for i in 1...curveSegments {
        t = step*Float(i)

        let a: Float = powf(1.0 - t, 3)
        let b: Float = 3.0*powf(1.0 - t, 2)*t
        let c: Float = 3.0*(1.0 - t)*powf(t, 2)
        let d: Float = powf(t, 3)

        // Compute the endpoint for this segment
        current.y = a*curveStartPosition.y + b*curveStartPositionTangent.y + c*curveEndPositionTangent.y + d*curveEndPosition.y
        current.x = a*curveStartPosition.x + b*curveStartPositionTangent.x + c*curveEndPositionTangent.x + d*curveEndPosition.x

        // Vector from previous to current
        let delta = Vector2(x: current.x - previous.x, y: current.y - previous.y)

        // The right hand normal to the delta vector
        let normal: Vector2 = Vector2Normalize(Vector2(x: -delta.y, y: delta.x))

        // The v texture coordinate of the segment (add up the length of all the segments so far)
        let v: Float = previousV + Vector2Length(delta)/Float(texRoad.height*2)

        // Make sure the start point has a normal
        if !tangentSet {
            previousTangent = normal
            tangentSet = true
        }

        // Extend out the normals from the previous and current points to get the quad for this segment
        let prevPosNormal: Vector2 = Vector2Add(previous, Vector2Scale(previousTangent, curveWidth))
        let prevNegNormal: Vector2 = Vector2Add(previous, Vector2Scale(previousTangent, -curveWidth))

        let currentPosNormal: Vector2 = Vector2Add(current, Vector2Scale(normal, curveWidth))
        let currentNegNormal: Vector2 = Vector2Add(current, Vector2Scale(normal, -curveWidth))

        // Draw the segment as a quad
        rlSetTexture(texRoad.id)
        rlBegin(RL_QUADS)
            rlColor4ub(255,255,255,255)
            rlNormal3f(0.0, 0.0, 1.0)

            rlTexCoord2f(0, previousV)
            rlVertex2f(prevNegNormal.x, prevNegNormal.y)

            rlTexCoord2f(1, previousV)
            rlVertex2f(prevPosNormal.x, prevPosNormal.y)

            rlTexCoord2f(1, v)
            rlVertex2f(currentPosNormal.x, currentPosNormal.y)

            rlTexCoord2f(0, v)
            rlVertex2f(currentNegNormal.x, currentNegNormal.y)
        rlEnd()

        // The current step is the start of the next step
        previous = current
        previousTangent = normal
        previousV = v
    }
}
