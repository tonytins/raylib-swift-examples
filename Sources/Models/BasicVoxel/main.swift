/*******************************************************************************************
*
*   raylib [models] example - basic voxel
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Tim Little (@timlittle) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Tim Little (@timlittle)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_basic_voxel.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
// A material's maps are a C array, indexed by the enum's raw value
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

let WORLD_SIZE = 8  // Size of our voxel world (8x8x8 cubes)

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - basic voxel")

DisableCursor()  // Lock mouse to window center

// Define the camera to look into our 3d world (first person)
var camera = Camera3D()
camera.position = Vector3(x: -2.0, y: 0.0, z: -2.0)  // Camera position at ground level
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Create a cube model
let cubeMesh: Mesh = GenMeshCube(1.0, 1.0, 1.0)  // Create a unit cube mesh
let cubeModel: Model = LoadModelFromMesh(cubeMesh)  // Convert mesh to a model
cubeModel.materials[0].maps[MATERIAL_MAP_DIFFUSE].color = .beige

// Initialize voxel world - fill with voxels
var voxels = Array(repeating: Array(repeating: Array(repeating: false, count: WORLD_SIZE), count: WORLD_SIZE), count: WORLD_SIZE)
for x in 0..<WORLD_SIZE {
    for y in 0..<WORLD_SIZE {
        for z in 0..<WORLD_SIZE {
            voxels[x][y][z] = true
        }
    }
}

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .firstPerson)

    // Handle voxel removal with mouse click
    // This method is quite inefficient. Ray marching through the voxel grid using DDA would be faster, but more complex.
    if IsMouseButtonPressed(.left) {
        // Cast a ray from the screen center (where crosshair would be)
        let screenCenter = Vector2(x: Float(GetScreenWidth())/2.0, y: Float(GetScreenHeight())/2.0)
        // C calls GetMouseRay(), a macro for GetScreenToWorldRay() that Swift can't see
        let ray: Ray = GetScreenToWorldRay(screenCenter, camera)

        // Check ray collision with all voxels
        var closestDistance: Float = 99999.0
        var closestVoxelPosition = Vector3(x: -1, y: -1, z: -1)
        var voxelFound = false
        for x in 0..<WORLD_SIZE {
            for y in 0..<WORLD_SIZE {
                for z in 0..<WORLD_SIZE {
                    if !voxels[x][y][z] { continue }  // Skip empty voxels

                    // Build a bounding box for this voxel
                    let position = Vector3(x: Float(x), y: Float(y), z: Float(z))
                    let box = BoundingBox(min: Vector3(x: position.x - 0.5, y: position.y - 0.5, z: position.z - 0.5), max: Vector3(x: position.x + 0.5, y: position.y + 0.5, z: position.z + 0.5))

                    // Check ray-box collision
                    let collision: RayCollision = GetRayCollisionBox(ray, box)
                    if collision.hit && (collision.distance < closestDistance) {
                        closestDistance = collision.distance
                        closestVoxelPosition = Vector3(x: Float(x), y: Float(y), z: Float(z))
                        voxelFound = true
                    }
                }
            }
        }

        // Remove the closest voxel if one was hit
        if voxelFound {
            voxels[Int(closestVoxelPosition.x)][Int(closestVoxelPosition.y)][Int(closestVoxelPosition.z)] = false
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            DrawGrid(10, 1.0)

            // Draw all voxels
            for x in 0..<WORLD_SIZE {
                for y in 0..<WORLD_SIZE {
                    for z in 0..<WORLD_SIZE {
                        if !voxels[x][y][z] { continue }

                        let position = Vector3(x: Float(x), y: Float(y), z: Float(z))
                        DrawModel(cubeModel, position, 1.0, .beige)
                        DrawCubeWires(position, 1.0, 1.0, 1.0, .black)
                    }
                }
            }

        EndMode3D()

        // Draw reference point for raycasting to delete blocks
        DrawCircle(GetScreenWidth()/2, GetScreenHeight()/2, 4, .red)

        DrawText("Left-click a voxel to remove it!", 10, 10, 20, .darkGray)
        DrawText("WASD to move, mouse to look around", 10, 35, 10, .gray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(cubeModel)

CloseWindow()
//--------------------------------------------------------------------------------------
