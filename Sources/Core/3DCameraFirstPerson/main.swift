/*******************************************************************************************
*
*   raylib [core] example - 3d camera first person
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.3, last time updated with raylib 1.3
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_3d_camera_first_person.c.
*   Altered from the original: translated from C to Swift; the commented-out
*   UpdateCameraPro() sample is left out.
*
********************************************************************************************/

import Raylib

let maxColumns = 20

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - 3d camera first person")

// Define the camera to look into our 3d world (position, target, up vector)
var camera = Camera()
camera.position = Vector3(x: 0.0, y: 2.0, z: 4.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 2.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 60.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

var cameraMode = CameraMode.firstPerson

// Generates some random columns
let heights = (0..<maxColumns).map { _ in Float(GetRandomValue(1, 12)) }
let positions = heights.map { height in
    Vector3(x: Float(GetRandomValue(-15, 15)), y: height / 2.0, z: Float(GetRandomValue(-15, 15)))
}
let colors = (0..<maxColumns).map { _ in
    Color(r: UInt8(GetRandomValue(20, 255)), g: UInt8(GetRandomValue(10, 55)), b: 30, a: 255)
}

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Switch camera mode
    let modeKeys: [(KeyboardKey, CameraMode)] = [
        (.one, .free), (.two, .firstPerson), (.three, .thirdPerson), (.four, .orbital),
    ]
    for (key, mode) in modeKeys where IsKeyPressed(key) {
        cameraMode = mode
        camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Reset roll
    }

    // Switch camera projection
    if IsKeyPressed(.p) {
        if camera.projection == .perspective {
            // Create isometric view
            cameraMode = .thirdPerson
            // Note: The target distance is related to the render distance in the orthographic projection
            camera.position = Vector3(x: 0.0, y: 2.0, z: -100.0)
            camera.target = Vector3(x: 0.0, y: 2.0, z: 0.0)
            camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
            camera.projection = .orthographic
            camera.fovy = 20.0  // near plane width in CAMERA_ORTHOGRAPHIC
            CameraYaw(&camera, -135 * DEG2RAD, true)
            CameraPitch(&camera, -45 * DEG2RAD, true, true, false)
        } else if camera.projection == .orthographic {
            // Reset to default view
            cameraMode = .thirdPerson
            camera.position = Vector3(x: 0.0, y: 2.0, z: 10.0)
            camera.target = Vector3(x: 0.0, y: 2.0, z: 0.0)
            camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
            camera.projection = .perspective
            camera.fovy = 60.0
        }
    }

    // Update camera computes movement internally depending on the camera mode
    // Some default standard keyboard/mouse inputs are hardcoded to simplify use
    // For advanced camera controls, it's recommended to compute camera movement manually
    UpdateCamera(&camera, cameraMode)  // Update camera
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawPlane(Vector3(x: 0.0, y: 0.0, z: 0.0), Vector2(x: 32.0, y: 32.0), .lightGray)  // Draw ground
            DrawCube(Vector3(x: -16.0, y: 2.5, z: 0.0), 1.0, 5.0, 32.0, .blue)  // Draw a blue wall
            DrawCube(Vector3(x: 16.0, y: 2.5, z: 0.0), 1.0, 5.0, 32.0, .lime)  // Draw a green wall
            DrawCube(Vector3(x: 0.0, y: 2.5, z: 16.0), 32.0, 5.0, 1.0, .gold)  // Draw a yellow wall

            // Draw some cubes around
            for i in 0..<maxColumns {
                DrawCube(positions[i], 2.0, heights[i], 2.0, colors[i])
                DrawCubeWires(positions[i], 2.0, heights[i], 2.0, .maroon)
            }

            // Draw player cube
            if cameraMode == .thirdPerson {
                DrawCube(camera.target, 0.5, 0.5, 0.5, .purple)
                DrawCubeWires(camera.target, 0.5, 0.5, 0.5, .darkPurple)
            }

        EndMode3D()

        // Draw info boxes
        DrawRectangle(5, 5, 330, 100, Fade(.skyBlue, 0.5))
        DrawRectangleLines(5, 5, 330, 100, .blue)

        DrawText("Camera controls:", 15, 15, 10, .black)
        DrawText("- Move keys: W, A, S, D, Space, Left-Ctrl", 15, 30, 10, .black)
        DrawText("- Look around: arrow keys or mouse", 15, 45, 10, .black)
        DrawText("- Camera mode keys: 1, 2, 3, 4", 15, 60, 10, .black)
        DrawText("- Zoom keys: num-plus, num-minus or mouse scroll", 15, 75, 10, .black)
        DrawText("- Camera projection key: P", 15, 90, 10, .black)

        DrawRectangle(600, 5, 195, 100, Fade(.skyBlue, 0.5))
        DrawRectangleLines(600, 5, 195, 100, .blue)

        let modeName = switch cameraMode {
        case .free: "FREE"
        case .firstPerson: "FIRST_PERSON"
        case .thirdPerson: "THIRD_PERSON"
        case .orbital: "ORBITAL"
        default: "CUSTOM"
        }
        let projectionName = switch camera.projection {
        case .perspective: "PERSPECTIVE"
        case .orthographic: "ORTHOGRAPHIC"
        default: "CUSTOM"
        }

        DrawText("Camera status:", 610, 15, 10, .black)
        DrawText("- Mode: \(modeName)", 610, 30, 10, .black)
        DrawText("- Projection: \(projectionName)", 610, 45, 10, .black)
        DrawText(TextFormat("- Position: (%06.3f, %06.3f, %06.3f)", camera.position.x, camera.position.y, camera.position.z), 610, 60, 10, .black)
        DrawText(TextFormat("- Target: (%06.3f, %06.3f, %06.3f)", camera.target.x, camera.target.y, camera.target.z), 610, 75, 10, .black)
        DrawText(TextFormat("- Up: (%06.3f, %06.3f, %06.3f)", camera.up.x, camera.up.y, camera.up.z), 610, 90, 10, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
