/*******************************************************************************************
*
*   raylib [models] example - mesh generation
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 1.8, last time updated with raylib 4.0
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2017-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_mesh_generation.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
// A material's maps are a C array, indexed by the enum's raw value
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

let NUM_MODELS = 9  // Parametric 3d shapes to generate

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - mesh generation")

// We generate a checked image for texturing
let checked: Image = GenImageChecked(2, 2, 1, 1, .red, .green)
let texture: Texture2D = LoadTextureFromImage(checked)
UnloadImage(checked)

var models = Array(repeating: Model(), count: NUM_MODELS)

models[0] = LoadModelFromMesh(GenMeshPlane(2, 2, 4, 3))
models[1] = LoadModelFromMesh(GenMeshCube(2.0, 1.0, 2.0))
models[2] = LoadModelFromMesh(GenMeshSphere(2, 32, 32))
models[3] = LoadModelFromMesh(GenMeshHemiSphere(2, 16, 16))
models[4] = LoadModelFromMesh(GenMeshCylinder(1, 2, 16))
models[5] = LoadModelFromMesh(GenMeshTorus(0.25, 4.0, 16, 32))
models[6] = LoadModelFromMesh(GenMeshKnot(1.0, 2.0, 16, 128))
models[7] = LoadModelFromMesh(GenMeshPoly(5, 2.0))
models[8] = LoadModelFromMesh(GenMeshCustom())

// NOTE: Generated meshes could be exported using ExportMesh()

// Set checked texture as default diffuse component for all models material
for i in 0..<NUM_MODELS { models[i].materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = texture }

// Define the camera to look into our 3d world
var camera = Camera(position: Vector3(x: 5.0, y: 5.0, z: 5.0), target: Vector3(x: 0.0, y: 0.0, z: 0.0), up: Vector3(x: 0.0, y: 1.0, z: 0.0), fovy: 45.0, projection: .perspective)

// Model drawing position
var position = Vector3(x: 0.0, y: 0.0, z: 0.0)

var currentModel = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .orbital)

    if IsMouseButtonPressed(.left) {
        currentModel = (currentModel + 1)%NUM_MODELS  // Cycle between the textures
    }

    if IsKeyPressed(.right) {
        currentModel += 1
        if currentModel >= NUM_MODELS { currentModel = 0 }
    } else if IsKeyPressed(.left) {
        currentModel -= 1
        if currentModel < 0 { currentModel = NUM_MODELS - 1 }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

           DrawModel(models[currentModel], position, 1.0, .white)
           DrawGrid(10, 1.0)

        EndMode3D()

        DrawRectangle(30, 400, 310, 30, Fade(.skyBlue, 0.5))
        DrawRectangleLines(30, 400, 310, 30, Fade(.darkBlue, 0.5))
        DrawText("MOUSE LEFT BUTTON to CYCLE PROCEDURAL MODELS", 40, 410, 10, .blue)

        switch currentModel {
            case 0: DrawText("PLANE", 680, 10, 20, .darkBlue)
            case 1: DrawText("CUBE", 680, 10, 20, .darkBlue)
            case 2: DrawText("SPHERE", 680, 10, 20, .darkBlue)
            case 3: DrawText("HEMISPHERE", 640, 10, 20, .darkBlue)
            case 4: DrawText("CYLINDER", 680, 10, 20, .darkBlue)
            case 5: DrawText("TORUS", 680, 10, 20, .darkBlue)
            case 6: DrawText("KNOT", 680, 10, 20, .darkBlue)
            case 7: DrawText("POLY", 680, 10, 20, .darkBlue)
            case 8: DrawText("Custom (triangle)", 580, 10, 20, .darkBlue)
            default: break  // currentModel is always 0..<NUM_MODELS
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Unload texture

// Unload models data (GPU VRAM)
for i in 0..<NUM_MODELS { UnloadModel(models[i]) }

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
// Generate a simple triangle mesh from code
// Room for count Floats from raylib's MemAlloc(), which zeroes it like calloc()
func AllocFloats(_ count: Int) -> UnsafeMutablePointer<Float> {
    guard let memory = MemAlloc(count*MemoryLayout<Float>.stride) else { fatalError("MemAlloc failed") }
    return memory.bindMemory(to: Float.self, capacity: count)
}

func GenMeshCustom() -> Mesh {
    var mesh = Mesh()
    mesh.triangleCount = 1
    mesh.vertexCount = mesh.triangleCount*3
    // raylib frees these with the mesh (UnloadModel), so they come from its allocator, MemAlloc(),
    // not from Swift arrays
    mesh.vertices = AllocFloats(Int(mesh.vertexCount)*3)  // 3 vertices, 3 coordinates each (x, y, z)
    mesh.texcoords = AllocFloats(Int(mesh.vertexCount)*2)  // 3 vertices, 2 coordinates each (x, y)
    mesh.normals = AllocFloats(Int(mesh.vertexCount)*3)  // 3 vertices, 3 coordinates each (x, y, z)

    // Vertex at (0, 0, 0)
    mesh.vertices[0] = 0
    mesh.vertices[1] = 0
    mesh.vertices[2] = 0
    mesh.normals[0] = 0
    mesh.normals[1] = 1
    mesh.normals[2] = 0
    mesh.texcoords[0] = 0
    mesh.texcoords[1] = 0

    // Vertex at (1, 0, 2)
    mesh.vertices[3] = 1
    mesh.vertices[4] = 0
    mesh.vertices[5] = 2
    mesh.normals[3] = 0
    mesh.normals[4] = 1
    mesh.normals[5] = 0
    mesh.texcoords[2] = 0.5
    mesh.texcoords[3] = 1.0

    // Vertex at (2, 0, 0)
    mesh.vertices[6] = 2
    mesh.vertices[7] = 0
    mesh.vertices[8] = 0
    mesh.normals[6] = 0
    mesh.normals[7] = 1
    mesh.normals[8] = 0
    mesh.texcoords[4] = 1
    mesh.texcoords[5] = 0

    // Upload mesh data from CPU (RAM) to GPU (VRAM) memory
    UploadMesh(&mesh, false)

    return mesh
}
