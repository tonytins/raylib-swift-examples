/*******************************************************************************************
*
*   raylib [shapes] example - ellipse collision
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Ziya (@Monjaris)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Ziya (@Monjaris)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_ellipse_collision.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// Check if point is inside ellipse
func CheckCollisionPointEllipse(_ point: Vector2, _ center: Vector2, _ rx: Float, _ ry: Float) -> Bool {
    let dx: Float = (point.x - center.x)/rx
    let dy: Float = (point.y - center.y)/ry
    return (dx*dx + dy*dy) <= 1.0
}

// Check if two ellipses collide
// Uses radial boundary distance in the direction between centers — scales correctly with radii
func CheckCollisionEllipses(_ c1: Vector2, _ rx1: Float, _ ry1: Float, _ c2: Vector2, _ rx2: Float, _ ry2: Float) -> Bool {
    let dx: Float = c2.x - c1.x
    let dy: Float = c2.y - c1.y
    let dist: Float = sqrtf(dx*dx + dy*dy)

    // Ellipses are on top of each other
    if dist == 0.0 { return true }

    let theta: Float = atan2f(dy, dx)
    let cosT: Float = cosf(theta)
    let sinT: Float = sinf(theta)

    // Radial distance from center to ellipse boundary in direction theta
    // r(theta) = (rx * ry) / sqrt((ry*cos)^2 + (rx*sin)^2)
    let r1: Float = (rx1*ry1)/sqrtf((ry1*cosT)*(ry1*cosT) + (rx1*sinT)*(rx1*sinT))
    let r2: Float = (rx2*ry2)/sqrtf((ry2*cosT)*(ry2*cosT) + (rx2*sinT)*(rx2*sinT))

    return dist <= (r1 + r2)
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - collision ellipses")
SetTargetFPS(60)

var ellipseACenter = Vector2(x: Float(screenWidth)/4, y: Float(screenHeight)/2)
var ellipseARx: Float = 120.0
var ellipseARy: Float = 70.0

var ellipseBCenter = Vector2(x: Float(screenWidth)*3/4, y: Float(screenHeight)/2)
var ellipseBRx: Float = 90.0
var ellipseBRy: Float = 140.0

// 0 = controlling A, 1 = controlling B
var controlled = 0

//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsKeyPressed(.a) { controlled = 0 }
    if IsKeyPressed(.b) { controlled = 1 }

    if controlled == 0 { ellipseACenter = GetMousePosition() }
    else { ellipseBCenter = GetMousePosition() }

    let ellipsesCollide = CheckCollisionEllipses( ellipseACenter, ellipseARx, ellipseARy, ellipseBCenter, ellipseBRx, ellipseBRy )

    let mouseInA = CheckCollisionPointEllipse(GetMousePosition(), ellipseACenter, ellipseARx, ellipseARy)
    let mouseInB = CheckCollisionPointEllipse(GetMousePosition(), ellipseBCenter, ellipseBRx, ellipseBRy)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawEllipse(Int(ellipseACenter.x), Int(ellipseACenter.y), ellipseARx, ellipseARy, ellipsesCollide ? Color.red : Color.blue)

        DrawEllipse(Int(ellipseBCenter.x), Int(ellipseBCenter.y), ellipseBRx, ellipseBRy, ellipsesCollide ? Color.red : Color.green)

        DrawEllipseLines(Int(ellipseACenter.x), Int(ellipseACenter.y), ellipseARx, ellipseARy, .white)

        DrawEllipseLines(Int(ellipseBCenter.x), Int(ellipseBCenter.y), ellipseBRx, ellipseBRy, .white)

        DrawCircleV(ellipseACenter, 4, .white)
        DrawCircleV(ellipseBCenter, 4, .white)

        if ellipsesCollide { DrawText("ELLIPSES COLLIDE", screenWidth/2 - 120, 40, 28, .red) }
        else { DrawText("NO COLLISION", screenWidth/2 - 80, 40, 28, .darkGray) }

        DrawText(controlled == 0 ? "Controlling: A" : "Controlling: B", 20, screenHeight - 40, 20, .yellow)

        if mouseInA && controlled != 0 { DrawText("Mouse inside ellipse A", 20, screenHeight - 70, 20, .blue) }
        if mouseInB && controlled != 1 { DrawText("Mouse inside ellipse B", 20, screenHeight - 70, 20, .green) }

        DrawText("Press [A] or [B] to switch control", 20, 20, 20, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
CloseWindow()
