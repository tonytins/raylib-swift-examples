/*******************************************************************************************
*
*   raylib [textures] example - framebuffer rendering
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.6, last time updated with raylib 5.6
*
*   Example contributed by Jack Boakes (@jackboakes) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2026 Jack Boakes (@jackboakes)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/textures/textures_framebuffer_rendering.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

//------------------------------------------------------------------------------------
// Module Functions Declaration
//------------------------------------------------------------------------------------

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450
let splitWidth: Int = screenWidth/2

InitWindow(screenWidth, screenHeight, "raylib [textures] example - framebuffer rendering")

// Camera to look at the 3D world
var subjectCamera = Camera3D()
subjectCamera.position = Vector3(x: 5.0, y: 5.0, z: 5.0)
subjectCamera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
subjectCamera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
subjectCamera.fovy = 45.0
subjectCamera.projection = .perspective

// Camera to observe the subject camera and 3D world
var observerCamera = Camera3D()
observerCamera.position = Vector3(x: 10.0, y: 10.0, z: 10.0)
observerCamera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
observerCamera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
observerCamera.fovy = 45.0
observerCamera.projection = .perspective

// Set up render textures
let observerTarget: RenderTexture2D = LoadRenderTexture(splitWidth, screenHeight)
let observerSource = Rectangle(x: 0.0, y: 0.0, width: Float(observerTarget.texture.width), height: -Float(observerTarget.texture.height))
let observerDest = Rectangle(x: 0.0, y: 0.0, width: Float(splitWidth), height: Float(screenHeight))

let subjectTarget: RenderTexture2D = LoadRenderTexture(splitWidth, screenHeight)
let subjectSource = Rectangle(x: 0.0, y: 0.0, width: Float(subjectTarget.texture.width), height: -Float(subjectTarget.texture.height))
let subjectDest = Rectangle(x: Float(splitWidth), y: 0.0, width: Float(splitWidth), height: Float(screenHeight))
let textureAspectRatio: Float = Float(subjectTarget.texture.width)/Float(subjectTarget.texture.height)

// Rectangles for cropping render texture
let captureSize: Float = 128.0
let cropSource = Rectangle(x: (Float(subjectTarget.texture.width) - captureSize)/2.0, y: (Float(subjectTarget.texture.height) - captureSize)/2.0, width: captureSize, height: -captureSize)
let cropDest = Rectangle(x: Float(splitWidth) + 20.0, y: 20.0, width: captureSize, height: captureSize)

SetTargetFPS(60)
DisableCursor()
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&observerCamera, .free)
    UpdateCamera(&subjectCamera, .orbital)

    if IsKeyPressed(.r) { observerCamera.target = Vector3(x: 0.0, y: 0.0, z: 0.0) }

    // Build LHS observer view texture
    BeginTextureMode(observerTarget)

        ClearBackground(.rayWhite)

        BeginMode3D(observerCamera)

            DrawGrid(10, 1.0)
            DrawCube(Vector3(x: 0.0, y: 0.0, z: 0.0), 2.0, 2.0, 2.0, .gold)
            DrawCubeWires(Vector3(x: 0.0, y: 0.0, z: 0.0), 2.0, 2.0, 2.0, .pink)
            DrawCameraPrism(subjectCamera, textureAspectRatio, .green)

        EndMode3D()

        DrawText("Observer View", 10, Int(observerTarget.texture.height) - 30, 20, .black)
        DrawText("WASD + Mouse to Move", 10, 10, 20, .darkGray)
        DrawText("Scroll to Zoom", 10, 30, 20, .darkGray)
        DrawText("R to Reset Observer Target", 10, 50, 20, .darkGray)

    EndTextureMode()

    // Build RHS subject view texture
    BeginTextureMode(subjectTarget)

        ClearBackground(.rayWhite)

        BeginMode3D(subjectCamera)

            DrawCube(Vector3(x: 0.0, y: 0.0, z: 0.0), 2.0, 2.0, 2.0, .gold)
            DrawCubeWires(Vector3(x: 0.0, y: 0.0, z: 0.0), 2.0, 2.0, 2.0, .pink)
            DrawGrid(10, 1.0)

        EndMode3D()

        DrawRectangleLines(Int((Float(subjectTarget.texture.width) - captureSize)/2.0), Int((Float(subjectTarget.texture.height) - captureSize)/2.0), Int(captureSize), Int(captureSize), .green)
        DrawText("Subject View", 10, Int(subjectTarget.texture.height) - 30, 20, .black)

    EndTextureMode()
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.black)

        // Draw observer texture LHS
        DrawTexturePro(observerTarget.texture, observerSource, observerDest, Vector2(x: 0.0, y: 0.0), 0.0, .white)

        // Draw subject texture RHS
        DrawTexturePro(subjectTarget.texture, subjectSource, subjectDest, Vector2(x: 0.0, y: 0.0), 0.0, .white)

        // Draw the small crop overlay on top
        DrawTexturePro(subjectTarget.texture, cropSource, cropDest, Vector2(x: 0.0, y: 0.0), 0.0, .white)
        DrawRectangleLinesEx(cropDest, 2, .black)

        // Draw split screen divider line
        DrawLine(splitWidth, 0, splitWidth, screenHeight, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(observerTarget)
UnloadRenderTexture(subjectTarget)

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
func DrawCameraPrism(_ camera: Camera3D, _ aspect: Float, _ color: Color) {
    let length: Float = Vector3Distance(camera.position, camera.target)
    // Define the 4 corners of the camera's prism plane sliced at the target in Normalized Device Coordinates
    let planeNDC: [Vector3] = [Vector3(x: -1.0, y: -1.0, z: 1.0), Vector3(x: 1.0, y: -1.0, z: 1.0), Vector3(x: 1.0, y: 1.0, z: 1.0), Vector3(x: -1.0, y: 1.0, z: 1.0)]  // Bottom Left // Bottom Right // Top Right // Top Left

    // Build the matrices
    let view: Matrix = GetCameraMatrix(camera)
    let proj: Matrix = MatrixPerspective(Double(camera.fovy*DEG2RAD), Double(aspect), 0.05, Double(length))
    // Combine view and projection so we can reverse the full camera transform
    let viewProj: Matrix = MatrixMultiply(view, proj)
    // Invert the view-projection matrix to unproject points from NDC space back into world space
    let inverseViewProj: Matrix = MatrixInvert(viewProj)

    // Transform the 4 plane corners from NDC into world space
    var corners = Array(repeating: Vector3(), count: 4)
    for i in 0..<4 {
        let x: Float = planeNDC[i].x
        let y: Float = planeNDC[i].y
        let z: Float = planeNDC[i].z

        // Multiply NDC position by the inverse view-projection matrix
        // This produces a homogeneous (x, y, z, w) position in world space
        let vx: Float = inverseViewProj.m0*x + inverseViewProj.m4*y + inverseViewProj.m8*z + inverseViewProj.m12
        let vy: Float = inverseViewProj.m1*x + inverseViewProj.m5*y + inverseViewProj.m9*z + inverseViewProj.m13
        let vz: Float = inverseViewProj.m2*x + inverseViewProj.m6*y + inverseViewProj.m10*z + inverseViewProj.m14
        let vw: Float = inverseViewProj.m3*x + inverseViewProj.m7*y + inverseViewProj.m11*z + inverseViewProj.m15

        corners[i] = Vector3(x: vx/vw, y: vy/vw, z: vz/vw)
    }

    // Draw the far plane sliced at the target
    DrawLine3D(corners[0], corners[1], color)
    DrawLine3D(corners[1], corners[2], color)
    DrawLine3D(corners[2], corners[3], color)
    DrawLine3D(corners[3], corners[0], color)

    // Draw the prism lines from the far plane to the camera position
    for i in 0..<4 {
        DrawLine3D(camera.position, corners[i], color)
    }
}
