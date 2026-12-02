/*******************************************************************************************
*
*   raylib [shaders] example - rounded rectangle
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Anstro Pleuton (@anstropleuton) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Anstro Pleuton (@anstropleuton)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shaders/shaders_rounded_rectangle.c.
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

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Rounded rectangle data
struct RoundedRectangle {
    var cornerRadius: Vector4 = Vector4()  // Individual corner radius (top-left, top-right, bottom-left, bottom-right)

    // Shadow variables
    var shadowRadius: Float = 0
    var shadowOffset: Vector2 = Vector2()
    var shadowScale: Float = 0

    // Border variables
    var borderThickness: Float = 0  // Inner-border thickness

    // Shader locations
    var rectangleLoc: Int = 0
    var radiusLoc: Int = 0
    var colorLoc: Int = 0
    var shadowRadiusLoc: Int = 0
    var shadowOffsetLoc: Int = 0
    var shadowScaleLoc: Int = 0
    var shadowColorLoc: Int = 0
    var borderThicknessLoc: Int = 0
    var borderColorLoc: Int = 0
}

//------------------------------------------------------------------------------------
// Module Functions Declaration
//------------------------------------------------------------------------------------
// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shaders] example - rounded rectangle")

// Load the shader
let shader: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/base.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/rounded_rectangle.fs"))

// Create a rounded rectangle
let roundedRectangle: RoundedRectangle = CreateRoundedRectangle(
    Vector4(x: 5.0, y: 10.0, z: 15.0, w: 20.0),  // Corner radius
    20.0,  // Shadow radius
    Vector2(x: 0.0, y: -5.0),  // Shadow offset
    0.95,  // Shadow scale
    5.0,  // Border thickness
    shader  // Shader
)

// Update shader uniforms
UpdateRoundedRectangle(roundedRectangle, shader)

let rectangleColor = Color.blue
let shadowColor = Color.darkBlue
let borderColor = Color.skyBlue

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        // Draw rectangle box with rounded corners using shader
        var rec = Rectangle(x: 50, y: 70, width: 110, height: 60)
        DrawRectangleLines(Int(rec.x) - 20, Int(rec.y) - 20, Int(rec.width) + 40, Int(rec.height) + 40, .darkGray)
        DrawText("Rounded rectangle", Int(rec.x) - 20, Int(rec.y) - 35, 10, .darkGray)

        // Flip Y axis to match shader coordinate system
        rec.y = Float(screenHeight) - rec.y - rec.height
        SetShaderValue(shader, roundedRectangle.rectangleLoc, [rec.x, rec.y, rec.width, rec.height] as [Float], .vec4)

        // Only rectangle color
        SetShaderValue(shader, roundedRectangle.colorLoc, [Float(rectangleColor.r)/255.0, Float(rectangleColor.g)/255.0, Float(rectangleColor.b)/255.0, Float(rectangleColor.a)/255.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.shadowColorLoc, [0.0, 0.0, 0.0, 0.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.borderColorLoc, [0.0, 0.0, 0.0, 0.0] as [Float], .vec4)

        BeginShaderMode(shader)
            DrawRectangle(0, 0, screenWidth, screenHeight, .white)
        EndShaderMode()

        // Draw rectangle shadow using shader
        rec = Rectangle(x: 50, y: 200, width: 110, height: 60)
        DrawRectangleLines(Int(rec.x) - 20, Int(rec.y) - 20, Int(rec.width) + 40, Int(rec.height) + 40, .darkGray)
        DrawText("Rounded rectangle shadow", Int(rec.x) - 20, Int(rec.y) - 35, 10, .darkGray)

        rec.y = Float(screenHeight) - rec.y - rec.height
        SetShaderValue(shader, roundedRectangle.rectangleLoc, [rec.x, rec.y, rec.width, rec.height] as [Float], .vec4)

        // Only shadow color
        SetShaderValue(shader, roundedRectangle.colorLoc, [0.0, 0.0, 0.0, 0.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.shadowColorLoc, [Float(shadowColor.r)/255.0, Float(shadowColor.g)/255.0, Float(shadowColor.b)/255.0, Float(shadowColor.a)/255.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.borderColorLoc, [0.0, 0.0, 0.0, 0.0] as [Float], .vec4)

        BeginShaderMode(shader)
            DrawRectangle(0, 0, screenWidth, screenHeight, .white)
        EndShaderMode()

        // Draw rectangle's border using shader
        rec = Rectangle(x: 50, y: 330, width: 110, height: 60)
        DrawRectangleLines(Int(rec.x) - 20, Int(rec.y) - 20, Int(rec.width) + 40, Int(rec.height) + 40, .darkGray)
        DrawText("Rounded rectangle border", Int(rec.x) - 20, Int(rec.y) - 35, 10, .darkGray)

        rec.y = Float(screenHeight) - rec.y - rec.height
        SetShaderValue(shader, roundedRectangle.rectangleLoc, [rec.x, rec.y, rec.width, rec.height] as [Float], .vec4)

        // Only border color
        SetShaderValue(shader, roundedRectangle.colorLoc, [0.0, 0.0, 0.0, 0.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.shadowColorLoc, [0.0, 0.0, 0.0, 0.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.borderColorLoc, [Float(borderColor.r)/255.0, Float(borderColor.g)/255.0, Float(borderColor.b)/255.0, Float(borderColor.a)/255.0] as [Float], .vec4)

        BeginShaderMode(shader)
            DrawRectangle(0, 0, screenWidth, screenHeight, .white)
        EndShaderMode()

        // Draw one more rectangle with all three colors
        rec = Rectangle(x: 240, y: 80, width: 500, height: 300)
        DrawRectangleLines(Int(rec.x) - 30, Int(rec.y) - 30, Int(rec.width) + 60, Int(rec.height) + 60, .darkGray)
        DrawText("Rectangle with all three combined", Int(rec.x) - 30, Int(rec.y) - 45, 10, .darkGray)

        rec.y = Float(screenHeight) - rec.y - rec.height
        SetShaderValue(shader, roundedRectangle.rectangleLoc, [rec.x, rec.y, rec.width, rec.height] as [Float], .vec4)

        // All three colors
        SetShaderValue(shader, roundedRectangle.colorLoc, [Float(rectangleColor.r)/255.0, Float(rectangleColor.g)/255.0, Float(rectangleColor.b)/255.0, Float(rectangleColor.a)/255.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.shadowColorLoc, [Float(shadowColor.r)/255.0, Float(shadowColor.g)/255.0, Float(shadowColor.b)/255.0, Float(shadowColor.a)/255.0] as [Float], .vec4)
        SetShaderValue(shader, roundedRectangle.borderColorLoc, [Float(borderColor.r)/255.0, Float(borderColor.g)/255.0, Float(borderColor.b)/255.0, Float(borderColor.a)/255.0] as [Float], .vec4)

        BeginShaderMode(shader)
            DrawRectangle(0, 0, screenWidth, screenHeight, .white)
        EndShaderMode()

        DrawText("(c) Rounded rectangle SDF by Iñigo Quilez. MIT License.", screenWidth - 300, screenHeight - 20, 10, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(shader)  // Unload shader

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//------------------------------------------------------------------------------------
// Module Functions Definitions
//------------------------------------------------------------------------------------

// Create a rounded rectangle and set uniform locations
func CreateRoundedRectangle(_ cornerRadius: Vector4, _ shadowRadius: Float, _ shadowOffset: Vector2, _ shadowScale: Float, _ borderThickness: Float, _ shader: Shader) -> RoundedRectangle {
    var rec = RoundedRectangle()
    rec.cornerRadius = cornerRadius
    rec.shadowRadius = shadowRadius
    rec.shadowOffset = shadowOffset
    rec.shadowScale = shadowScale
    rec.borderThickness = borderThickness

    // Get shader uniform locations
    rec.rectangleLoc = GetShaderLocation(shader, "rectangle")
    rec.radiusLoc = GetShaderLocation(shader, "radius")
    rec.colorLoc = GetShaderLocation(shader, "color")
    rec.shadowRadiusLoc = GetShaderLocation(shader, "shadowRadius")
    rec.shadowOffsetLoc = GetShaderLocation(shader, "shadowOffset")
    rec.shadowScaleLoc = GetShaderLocation(shader, "shadowScale")
    rec.shadowColorLoc = GetShaderLocation(shader, "shadowColor")
    rec.borderThicknessLoc = GetShaderLocation(shader, "borderThickness")
    rec.borderColorLoc = GetShaderLocation(shader, "borderColor")

    UpdateRoundedRectangle(rec, shader)

    return rec
}

// Update rounded rectangle uniforms
func UpdateRoundedRectangle(_ rec: RoundedRectangle, _ shader: Shader) {
    SetShaderValue(shader, rec.radiusLoc, [rec.cornerRadius.x, rec.cornerRadius.y, rec.cornerRadius.z, rec.cornerRadius.w] as [Float], .vec4)
    // C passes pointers into rec; Swift parameters can't be passed with &, so these are copies
    var shadowRadius = rec.shadowRadius
    var shadowScale = rec.shadowScale
    var borderThickness = rec.borderThickness
    SetShaderValue(shader, rec.shadowRadiusLoc, &shadowRadius, .float)
    SetShaderValue(shader, rec.shadowOffsetLoc, [rec.shadowOffset.x, rec.shadowOffset.y] as [Float], .vec2)
    SetShaderValue(shader, rec.shadowScaleLoc, &shadowScale, .float)
    SetShaderValue(shader, rec.borderThicknessLoc, &borderThickness, .float)
}
