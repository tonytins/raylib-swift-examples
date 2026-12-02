/*******************************************************************************************
*
*   raylib [models] example - point rendering
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 5.0, last time updated with raylib 5.0
*
*   Example contributed by Reese Gallagher (@satchelfrost) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2024-2025 Reese Gallagher (@satchelfrost)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_point_rendering.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_POINTS = 10000000  // 10 million
let MIN_POINTS = 1000  // 1 thousand

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - point rendering")

var camera = Camera(
    position: Vector3(x: 3.0, y: 3.0, z: 3.0),
    target: Vector3(x: 0.0, y: 0.0, z: 0.0),
    up: Vector3(x: 0.0, y: 1.0, z: 0.0),
    fovy: 45.0,
    projection: .perspective
)

let position = Vector3(x: 0.0, y: 0.0, z: 0.0)
var useDrawModelPoints = true
var numPointsChanged = false
var numPoints = 1000

var mesh: Mesh = GenMeshPoints(numPoints)
var model: Model = LoadModelFromMesh(mesh)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    if IsKeyPressed(.space) { useDrawModelPoints = !useDrawModelPoints }
    if IsKeyPressed(.up) {
        numPoints = (numPoints*10 > MAX_POINTS) ? MAX_POINTS : numPoints*10
        numPointsChanged = true
    }
    if IsKeyPressed(.down) {
        numPoints = (numPoints/10 < MIN_POINTS) ? MIN_POINTS : numPoints/10
        numPointsChanged = true
    }

    // Upload a different point cloud size
    if numPointsChanged {
        UnloadModel(model)
        mesh = GenMeshPoints(numPoints)
        model = LoadModelFromMesh(mesh)
        numPointsChanged = false
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.black)

        BeginMode3D(camera)
            // The new method only uploads the points once to the GPU
            if useDrawModelPoints { DrawModelPoints(model, position, 1.0, .white) }
            else {
                // The old method must continually draw the "points" (lines)
                for i in 0..<numPoints {
                    let pos = Vector3(x: mesh.vertices[i*3 + 0], y: mesh.vertices[i*3 + 1], z: mesh.vertices[i*3 + 2])
                    let color = Color(r: mesh.colors[i*4 + 0], g: mesh.colors[i*4 + 1], b: mesh.colors[i*4 + 2], a: mesh.colors[i*4 + 3])

                    DrawPoint3D(pos, color)
                }
            }

            // Draw a unit sphere for reference
            DrawSphereWires(position, 1.0, 10, 10, .yellow)
        EndMode3D()

        // Draw UI text
        DrawText("Point Count: \(numPoints)", 10, screenHeight - 50, 40, .white)
        DrawText("UP - Increase points", 10, 40, 20, .white)
        DrawText("DOWN - Decrease points", 10, 70, 20, .white)
        DrawText("SPACE - Drawing function", 10, 100, 20, .white)

        if useDrawModelPoints { DrawText("Using: DrawModelPoints()", 10, 130, 20, .green) }
        else { DrawText("Using: DrawPoint3D()", 10, 130, 20, .red) }

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(model)

CloseWindow()
//--------------------------------------------------------------------------------------

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
// Generate a spherical point cloud
func GenMeshPoints(_ numPoints: Int) -> Mesh {
    // raylib frees mesh data itself in UnloadModel(), so it comes from MemAlloc(), not Swift arrays
    guard let vertices = MemAlloc(numPoints*3*MemoryLayout<Float>.stride),
          let colors = MemAlloc(numPoints*4*MemoryLayout<UInt8>.stride) else { fatalError("MemAlloc failed") }
    var mesh = Mesh()
    mesh.triangleCount = 1
    mesh.vertexCount = Int32(numPoints)
    mesh.vertices = vertices.bindMemory(to: Float.self, capacity: numPoints*3)
    mesh.colors = colors.bindMemory(to: UInt8.self, capacity: numPoints*4)

    // REF: https://en.wikipedia.org/wiki/Spherical_coordinate_system
    for i in 0..<numPoints {
        // C scales rand() by RAND_MAX; Float.random(in:) gives the same 0...1 range directly
        let theta = Float(PI)*Float.random(in: 0...1)
        let phi = 2.0*Float(PI)*Float.random(in: 0...1)
        let r = 10.0*Float.random(in: 0...1)

        mesh.vertices[i*3 + 0] = r*sinf(theta)*cosf(phi)
        mesh.vertices[i*3 + 1] = r*sinf(theta)*sinf(phi)
        mesh.vertices[i*3 + 2] = r*cosf(theta)

        let color: Color = ColorFromHSV(r*360.0, 1.0, 1.0)

        mesh.colors[i*4 + 0] = color.r
        mesh.colors[i*4 + 1] = color.g
        mesh.colors[i*4 + 2] = color.b
        mesh.colors[i*4 + 3] = color.a
    }

    // Upload mesh data from CPU (RAM) to GPU (VRAM) memory
    UploadMesh(&mesh, false)

    return mesh
}

// Draw a model points
// WARNING: OpenGL ES 2.0 does not support point mode drawing
func DrawModelPoints(_ model: Model, _ position: Vector3, _ scale: Float, _ tint: Color) {
    rlEnablePointMode()
    rlDisableBackfaceCulling()

    DrawModel(model, position, scale, tint)

    rlEnableBackfaceCulling()
    rlDisablePointMode()
}

// Draw a model points
// WARNING: OpenGL ES 2.0 does not support point mode drawing
func DrawModelPointsEx(_ model: Model, _ position: Vector3, _ rotationAxis: Vector3, _ rotationAngle: Float, _ scale: Vector3, _ tint: Color) {
    rlEnablePointMode()
    rlDisableBackfaceCulling()

    DrawModelEx(model, position, rotationAxis, rotationAngle, scale, tint)

    rlEnableBackfaceCulling()
    rlDisablePointMode()
}
