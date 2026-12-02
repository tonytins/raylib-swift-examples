/*******************************************************************************************
*
*   raylib [models] example - mesh picking
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 1.7, last time updated with raylib 4.0
*
*   Example contributed by Joel Davis (@joeld42) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Joel Davis (@joeld42) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_mesh_picking.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads "resources/..." relative to the working
// directory, which only works when run from the examples/models folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
// A material's maps are a C array, indexed by the enum's raw value
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

// C redefines FLT_MAX as a literal; Swift has the value built in
let FLT_MAX = Float.greatestFiniteMagnitude  // Maximum value of a float, from bit pattern 01111111011111111111111111111111

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - mesh picking")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 20.0, y: 20.0, z: 20.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 8.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.6, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

var ray = Ray()  // Picking ray

let tower: Model = LoadModel(resourcePath("models/obj/turret.obj"))  // Load OBJ model
let texture: Texture2D = LoadTexture(resourcePath("models/obj/turret_diffuse.png"))  // Load model texture
tower.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture  // Set model diffuse texture

let towerPos = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Set model position
let towerBBox: BoundingBox = GetMeshBoundingBox(tower.meshes[0])  // Get mesh bounding box

// Ground quad
let g0: Vector3 = Vector3(x: -50.0, y: 0.0, z: -50.0)
let g1: Vector3 = Vector3(x: -50.0, y: 0.0, z: 50.0)
let g2: Vector3 = Vector3(x: 50.0, y: 0.0, z: 50.0)
let g3: Vector3 = Vector3(x: 50.0, y: 0.0, z: -50.0)

// Test triangle
let ta: Vector3 = Vector3(x: -25.0, y: 0.5, z: 0.0)
let tb: Vector3 = Vector3(x: -4.0, y: 2.5, z: 1.0)
let tc: Vector3 = Vector3(x: -8.0, y: 6.5, z: 0.0)

var bary = Vector3(x: 0.0, y: 0.0, z: 0.0)

// Test sphere
let sp: Vector3 = Vector3(x: -30.0, y: 5.0, z: 5.0)
let sr: Float = 4.0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------
// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsCursorHidden() { UpdateCamera(&camera, .firstPerson) }  // Update camera

    // Toggle camera controls
    if IsMouseButtonPressed(.right) {
        if IsCursorHidden() { EnableCursor() }
        else { DisableCursor() }
    }

    // Display information about closest hit
    var collision = RayCollision()
    var hitObjectName = "None"
    collision.distance = FLT_MAX
    collision.hit = false
    var cursorColor = Color.white

    // Get ray and test against objects
    ray = GetScreenToWorldRay(GetMousePosition(), camera)

    // Check ray collision against ground quad
    let groundHitInfo: RayCollision = GetRayCollisionQuad(ray, g0, g1, g2, g3)

    if (groundHitInfo.hit) && (groundHitInfo.distance < collision.distance) {
        collision = groundHitInfo
        cursorColor = .green
        hitObjectName = "Ground"
    }

    // Check ray collision against test triangle
    let triHitInfo: RayCollision = GetRayCollisionTriangle(ray, ta, tb, tc)

    if (triHitInfo.hit) && (triHitInfo.distance < collision.distance) {
        collision = triHitInfo
        cursorColor = .purple
        hitObjectName = "Triangle"

        bary = Vector3Barycenter(collision.point, ta, tb, tc)
    }

    // Check ray collision against test sphere
    let sphereHitInfo: RayCollision = GetRayCollisionSphere(ray, sp, sr)

    if (sphereHitInfo.hit) && (sphereHitInfo.distance < collision.distance) {
        collision = sphereHitInfo
        cursorColor = .orange
        hitObjectName = "Sphere"
    }

    // Check ray collision against bounding box first, before trying the full ray-mesh test
    let boxHitInfo: RayCollision = GetRayCollisionBox(ray, towerBBox)

    if (boxHitInfo.hit) && (boxHitInfo.distance < collision.distance) {
        collision = boxHitInfo
        cursorColor = .orange
        hitObjectName = "Box"

        // Check ray collision against model meshes
        var meshHitInfo = RayCollision()
        for m in 0..<Int(tower.meshCount) {
            // NOTE: We consider the model.transform for the collision check but
            // it can be checked against any transform Matrix, used when checking against same
            // model drawn multiple times with multiple transforms
            meshHitInfo = GetRayCollisionMesh(ray, tower.meshes[m], tower.transform)
            if meshHitInfo.hit {
                // Save the closest hit mesh
                if (!collision.hit) || (collision.distance > meshHitInfo.distance) { collision = meshHitInfo }

                break  // Stop once one mesh collision is detected, the colliding mesh is m
            }
        }

        if meshHitInfo.hit {
            collision = meshHitInfo
            cursorColor = .orange
            hitObjectName = "Mesh"
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            // Draw the tower
            // WARNING: If scale is different than 1.0f,
            // not considered by GetRayCollisionModel()
            DrawModel(tower, towerPos, 1.0, .white)

            // Draw the test triangle
            DrawLine3D(ta, tb, .purple)
            DrawLine3D(tb, tc, .purple)
            DrawLine3D(tc, ta, .purple)

            // Draw the test sphere
            DrawSphereWires(sp, sr, 8, 8, .purple)

            // Draw the mesh bbox if we hit it
            if boxHitInfo.hit { DrawBoundingBox(towerBBox, .lime) }

            // If we hit something, draw the cursor at the hit point
            if collision.hit {
                DrawCube(collision.point, 0.3, 0.3, 0.3, cursorColor)
                DrawCubeWires(collision.point, 0.3, 0.3, 0.3, .red)

                var normalEnd: Vector3 = Vector3()
                normalEnd.x = collision.point.x + collision.normal.x
                normalEnd.y = collision.point.y + collision.normal.y
                normalEnd.z = collision.point.z + collision.normal.z

                DrawLine3D(collision.point, normalEnd, .red)
            }

            DrawRay(ray, .maroon)

            DrawGrid(10, 10.0)

        EndMode3D()

        // Draw some debug GUI text
        DrawText("Hit Object: \(hitObjectName)", 10, 50, 10, .black)

        if collision.hit {
            let ypos = 70

            DrawText(TextFormat("Distance: %3.2f", collision.distance), 10, ypos, 10, .black)

            DrawText(TextFormat("Hit Pos: %3.2f %3.2f %3.2f", collision.point.x, collision.point.y, collision.point.z), 10, ypos + 15, 10, .black)

            DrawText(TextFormat("Hit Norm: %3.2f %3.2f %3.2f", collision.normal.x, collision.normal.y, collision.normal.z), 10, ypos + 30, 10, .black)

            if triHitInfo.hit && hitObjectName == "Triangle" {
                DrawText(TextFormat("Barycenter: %3.2f %3.2f %3.2f", bary.x, bary.y, bary.z), 10, ypos + 45, 10, .black)
            }
        }

        DrawText("Right click mouse to toggle camera controls", 10, 430, 10, .gray)

        DrawText("(c) Turret 3D model by Alberto Cano", screenWidth - 200, screenHeight - 20, 10, .gray)

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(tower)  // Unload model
UnloadTexture(texture)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
