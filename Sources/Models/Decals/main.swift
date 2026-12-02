/*******************************************************************************************
*
*   raylib [models] example - decals
*
*   Example complexity rating: [★★★★] 4/4
*
*   Example originally created with raylib 6.0, last time updated with raylib 6.0
*
*   Example contributed by JP Mortiboys (@themushroompirates) and reviewed by Ramon Santamaria (@raysan5)
*   Based on previous work by @mrdoob
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 JP Mortiboys (@themushroompirates) and Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_decals.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory; MeshBuilder uses Swift
*   arrays instead of MemAlloc() buffers, so there's no static data to free at the end;
*   indexed meshes read whole vertices; the Hide Model button is placed on screen.
*
********************************************************************************************/

import Foundation
import Raylib

// SwiftPM copies this example's resources folder into its bundle, so the files are found
// wherever the example runs from. C loads resourcePath("...") relative to the working
// directory, which only works when run from the examples/models folder.
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}

// raylib's MATERIAL_MAP_DIFFUSE is a macro for MATERIAL_MAP_ALBEDO, which Swift can't see.
let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)

let MAX_DECALS = 256

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// C grows its own MemAlloc() buffers here; Swift arrays grow by themselves
struct MeshBuilder {
    var vertices: [Vector3] = []
    var uvs: [Vector2] = []
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

SetConfigFlags(.msaa4xHint)
InitWindow(screenWidth, screenHeight, "raylib [models] example - decals")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 5.0, y: 5.0, z: 5.0)  // Camera position
camera.target = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.6, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load character model
let model: Model = LoadModel(resourcePath("models/obj/character.obj"))

// Apply character skin
let modelTexture: Texture2D = LoadTexture(resourcePath("models/obj/character_diffuse.png"))
SetTextureFilter(modelTexture, .bilinear)
model.materials[0].maps[MATERIAL_MAP_DIFFUSE].texture = modelTexture

let modelBBox: BoundingBox = GetMeshBoundingBox(model.meshes[0])  // Get mesh bounding box

camera.target = Vector3Lerp(modelBBox.min, modelBBox.max, 0.5)
camera.position = Vector3Scale(modelBBox.max, 1.0)
camera.position.x *= 0.1

let modelSize = fminf(
    fminf(fabsf(modelBBox.max.x - modelBBox.min.x), fabsf(modelBBox.max.y - modelBBox.min.y)),
    fabsf(modelBBox.max.z - modelBBox.min.z))

camera.position = Vector3(x: 0.0, y: modelBBox.max.y*1.2, z: modelSize*3.0)

let decalSize = modelSize*0.25
let decalOffset: Float = 0.01

var placementCube: Model = LoadModelFromMesh(GenMeshCube(decalSize, decalSize, decalSize))
placementCube.materials[0].maps[0].color = .lime

let decalMaterial: Material = LoadMaterialDefault()
decalMaterial.maps[0].color = .yellow

var decalImage: Image = LoadImage(resourcePath("raylib_logo.png"))
ImageResizeNN(&decalImage, Int(decalImage.width)/4, Int(decalImage.height)/4)
let decalTexture: Texture = LoadTextureFromImage(decalImage)
UnloadImage(decalImage)

SetTextureFilter(decalTexture, .bilinear)
decalMaterial.maps[MATERIAL_MAP_DIFFUSE].texture = decalTexture
decalMaterial.maps[MATERIAL_MAP_DIFFUSE].color = .rayWhite

var showModel = true
// C keeps a fixed array of MAX_DECALS and a count; the array's count does both jobs here
var decalModels: [Model] = []

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsMouseButtonDown(.right) { UpdateCamera(&camera, .thirdPerson) }

    // Display information about closest hit
    var collision = RayCollision()
    collision.distance = Float.greatestFiniteMagnitude
    collision.hit = false

    // Get mouse ray
    let ray: Ray = GetScreenToWorldRay(GetMousePosition(), camera)

    // Check ray collision against bounding box first, before trying the full ray-mesh test
    let boxHitInfo: RayCollision = GetRayCollisionBox(ray, modelBBox)

    if boxHitInfo.hit && decalModels.count < MAX_DECALS {
        // Check ray collision against model meshes
        var meshHitInfo = RayCollision()
        for m in 0..<Int(model.meshCount) {
            // NOTE: We consider the model.transform for the collision check but
            // it can be checked against any transform Matrix, used when checking against same
            // model drawn multiple times with multiple transforms
            meshHitInfo = GetRayCollisionMesh(ray, model.meshes[m], model.transform)
            if meshHitInfo.hit {
                // Save the closest hit mesh
                if !collision.hit || collision.distance > meshHitInfo.distance { collision = meshHitInfo }
            }
        }

        // As in C, a hit on the last mesh wins over a closer one; the character has one mesh
        if meshHitInfo.hit { collision = meshHitInfo }
    }

    // Add decal to mesh on hit point
    if collision.hit && IsMouseButtonPressed(.left) && decalModels.count < MAX_DECALS {
        // Create the transformation to project the decal
        let origin: Vector3 = Vector3Add(collision.point, Vector3Scale(collision.normal, 1.0))
        var splat: Matrix = MatrixLookAt(collision.point, origin, Vector3(x: 0.0, y: 1.0, z: 0.0))

        // Spin the placement around a bit
        splat = MatrixMultiply(splat, MatrixRotateZ(DEG2RAD*Float(GetRandomValue(-180, 180))))

        let decalMesh: Mesh = GenMeshDecal(model, splat, decalSize, decalOffset)

        if decalMesh.vertexCount > 0 {
            let decalModel: Model = LoadModelFromMesh(decalMesh)
            decalModel.materials[0].maps[0] = decalMaterial.maps[0]
            decalModels.append(decalModel)
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.rayWhite)

        BeginMode3D(camera)
            // Draw the model at the origin and default scale
            if showModel { DrawModel(model, Vector3(x: 0.0, y: 0.0, z: 0.0), 1.0, .white) }

            // Draw the decal models
            for decalModel in decalModels { DrawModel(decalModel, Vector3(), 1.0, .white) }

            // If we hit the mesh, draw the box for the decal
            if collision.hit {
                let origin: Vector3 = Vector3Add(collision.point, Vector3Scale(collision.normal, 1.0))
                let splat: Matrix = MatrixLookAt(collision.point, origin, Vector3(x: 0, y: 1, z: 0))
                placementCube.transform = MatrixInvert(splat)
                DrawModel(placementCube, Vector3(), 1.0, Fade(.white, 0.5))
            }

            DrawGrid(10, 10.0)
        EndMode3D()

        var yPos: Float = 10
        let x0 = Float(GetScreenWidth()) - 300.0
        let x1 = x0 + 100
        let x2 = x1 + 100

        DrawText("Vertices", Int(x1), Int(yPos), 10, .lime)
        DrawText("Triangles", Int(x2), Int(yPos), 10, .lime)
        yPos += 15

        var vertexCount = 0
        var triangleCount = 0

        for i in 0..<Int(model.meshCount) {
            vertexCount += Int(model.meshes[i].vertexCount)
            triangleCount += Int(model.meshes[i].triangleCount)
        }

        DrawText("Main model", Int(x0), Int(yPos), 10, .lime)
        DrawText("\(vertexCount)", Int(x1), Int(yPos), 10, .lime)
        DrawText("\(triangleCount)", Int(x2), Int(yPos), 10, .lime)
        yPos += 15

        for (i, decalModel) in decalModels.enumerated() {
            if i == 20 {
                DrawText("...", Int(x0), Int(yPos), 10, .lime)
                yPos += 15
            }

            if i < 20 {
                DrawText("Decal #\(i + 1)", Int(x0), Int(yPos), 10, .lime)
                DrawText("\(decalModel.meshes[0].vertexCount)", Int(x1), Int(yPos), 10, .lime)
                DrawText("\(decalModel.meshes[0].triangleCount)", Int(x2), Int(yPos), 10, .lime)
                yPos += 15
            }

            vertexCount += Int(decalModel.meshes[0].vertexCount)
            triangleCount += Int(decalModel.meshes[0].triangleCount)
        }

        DrawText("TOTAL", Int(x0), Int(yPos), 10, .lime)
        DrawText("\(vertexCount)", Int(x1), Int(yPos), 10, .lime)
        DrawText("\(triangleCount)", Int(x2), Int(yPos), 10, .lime)
        yPos += 15

        DrawText("Hold RMB to move camera", 10, 430, 10, .gray)
        DrawText("(c) Character model and texture from kenney.nl", screenWidth - 260, screenHeight - 20, 10, .gray)

        // UI elements
        // C places this button at screenHeight - 1000, off the top of the window; it's
        // meant to sit beside Clear Decals
        if GuiButton(Rectangle(x: 10, y: Float(screenHeight) - 100.0, width: 100, height: 60), showModel ? "Hide Model" : "Show Model") { showModel = !showModel }

        if GuiButton(Rectangle(x: 10 + 110, y: Float(screenHeight) - 100.0, width: 100, height: 60), "Clear Decals") {
            // Clear decals, unload all decal models
            for decalModel in decalModels { UnloadModel(decalModel) }
            decalModels.removeAll()
        }

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadModel(model)
UnloadTexture(modelTexture)

// Unload decal models
for decalModel in decalModels { UnloadModel(decalModel) }

UnloadTexture(decalTexture)

// C frees its static mesh builders here; Swift frees the arrays itself

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Add triangles to mesh builder
func AddTriangleToMeshBuilder(_ mb: inout MeshBuilder, _ vertices: [Vector3]) {
    // Add 3 vertices
    mb.vertices.append(contentsOf: vertices.prefix(3))
}

// Build a Mesh from MeshBuilder data
func BuildMesh(_ mb: MeshBuilder) -> Mesh {
    let vertexCount = mb.vertices.count

    // raylib frees mesh data itself in UnloadModel(), so it comes from MemAlloc(), not Swift arrays
    var outMesh = Mesh()
    outMesh.vertexCount = Int32(vertexCount)
    outMesh.triangleCount = Int32(vertexCount/3)
    guard let vertices = MemAlloc(vertexCount*3*MemoryLayout<Float>.stride) else { fatalError("MemAlloc failed") }
    outMesh.vertices = vertices.bindMemory(to: Float.self, capacity: vertexCount*3)
    if !mb.uvs.isEmpty {
        guard let texcoords = MemAlloc(vertexCount*2*MemoryLayout<Float>.stride) else { fatalError("MemAlloc failed") }
        outMesh.texcoords = texcoords.bindMemory(to: Float.self, capacity: vertexCount*2)
    }

    for i in 0..<vertexCount {
        outMesh.vertices[3*i + 0] = mb.vertices[i].x
        outMesh.vertices[3*i + 1] = mb.vertices[i].y
        outMesh.vertices[3*i + 2] = mb.vertices[i].z

        if !mb.uvs.isEmpty {
            outMesh.texcoords[2*i + 0] = mb.uvs[i].x
            outMesh.texcoords[2*i + 1] = mb.uvs[i].y
        }
    }

    UploadMesh(&outMesh, false)

    return outMesh
}

// Clip segment
func ClipSegment(_ v0: Vector3, _ v1: Vector3, _ p: Vector3, _ s: Float) -> Vector3 {
    let d0 = Vector3DotProduct(v0, p) - s
    let d1 = Vector3DotProduct(v1, p) - s
    let s0 = d0/(d0 - d1)

    let position: Vector3 = Vector3Lerp(v0, v1, s0)

    return position
}

// Generate mesh decals for provided model
func GenMeshDecal(_ target: Model, _ projection: Matrix, _ decalSize: Float, _ decalOffset: Float) -> Mesh {
    // We're going to use these to build up our decal meshes
    // C keeps them in static storage between calls; Swift arrays make that unnecessary
    var meshBuilders = [MeshBuilder(), MeshBuilder()]

    // We're going to need the inverse matrix
    let invProj: Matrix = MatrixInvert(projection)

    // We'll be flip-flopping between the two mesh builders
    // Reading from one and writing to the other, then swapping
    var mbIndex = 0

    // First pass, just get any triangle inside the bounding box (for each mesh of the model)
    for meshIndex in 0..<Int(target.meshCount) {
        let mesh: Mesh = target.meshes[meshIndex]
        for tri in 0..<Int(mesh.triangleCount) {
            var vertices = [Vector3](repeating: Vector3(), count: 3)

            // The way we calculate the vertices of the mesh triangle
            // depend on whether the mesh vertices are indexed or not
            if let indices = mesh.indices {
                for v in 0..<3 {
                    // C reads component v of all three vertices here, which mixes them up;
                    // this reads all three components of vertex v, like the branch below
                    let index = 3*Int(indices[3*tri + v])
                    vertices[v] = Vector3(x: mesh.vertices[index + 0], y: mesh.vertices[index + 1], z: mesh.vertices[index + 2])
                }
            } else {
                for v in 0..<3 {
                    vertices[v] = Vector3(
                        x: mesh.vertices[3*3*tri + 3*v + 0],
                        y: mesh.vertices[3*3*tri + 3*v + 1],
                        z: mesh.vertices[3*3*tri + 3*v + 2]
                    )
                }
            }

            // Transform all 3 vertices of the triangle
            // and check if they are inside our decal box
            var insideCount = 0
            for i in 0..<3 {
                // To projection space
                let v: Vector3 = Vector3Transform(vertices[i], projection)

                if fabsf(v.x) < decalSize || fabsf(v.y) <= decalSize || fabsf(v.z) <= decalSize { insideCount += 1 }

                // We need to keep the transformed vertex
                vertices[i] = v
            }

            // If any of them are inside, we add the triangle - we'll clip it later
            if insideCount > 0 { AddTriangleToMeshBuilder(&meshBuilders[mbIndex], vertices) }
        }
    }

    // Clipping time! We need to clip against all 6 directions
    let planes: [Vector3] = [
        Vector3(x: 1, y: 0, z: 0),
        Vector3(x: -1, y: 0, z: 0),
        Vector3(x: 0, y: 1, z: 0),
        Vector3(x: 0, y: -1, z: 0),
        Vector3(x: 0, y: 0, z: 1),
        Vector3(x: 0, y: 0, z: -1),
    ]

    for face in 0..<6 {
        // Swap current model builder (so we read from the one we just wrote to)
        mbIndex = 1 - mbIndex

        // C points at both builders; Swift reads a copy of the input and writes the output in place
        let inMesh = meshBuilders[1 - mbIndex]

        // Reset write builder
        meshBuilders[mbIndex].vertices.removeAll(keepingCapacity: true)

        let s: Float = 0.5*decalSize

        for i in stride(from: 0, to: inMesh.vertices.count, by: 3) {
            var nV1 = Vector3(), nV2 = Vector3(), nV3 = Vector3(), nV4 = Vector3()

            let d1 = Vector3DotProduct(inMesh.vertices[i + 0], planes[face]) - s
            let d2 = Vector3DotProduct(inMesh.vertices[i + 1], planes[face]) - s
            let d3 = Vector3DotProduct(inMesh.vertices[i + 2], planes[face]) - s

            let v1Out = d1 > 0
            let v2Out = d2 > 0
            let v3Out = d3 > 0

            // Calculate, how many vertices of the face lie outside of the clipping plane
            let total = [v1Out, v2Out, v3Out].filter { $0 }.count

            switch total {
            case 0:
                // The entire face lies inside of the plane, no clipping needed
                AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [inMesh.vertices[i], inMesh.vertices[i + 1], inMesh.vertices[i + 2]])
            case 1:
                // One vertex lies outside of the plane, perform clipping
                if v1Out {
                    nV1 = inMesh.vertices[i + 1]
                    nV2 = inMesh.vertices[i + 2]
                    nV3 = ClipSegment(inMesh.vertices[i], nV1, planes[face], s)
                    nV4 = ClipSegment(inMesh.vertices[i], nV2, planes[face], s)
                }

                if v2Out {
                    nV1 = inMesh.vertices[i]
                    nV2 = inMesh.vertices[i + 2]
                    nV3 = ClipSegment(inMesh.vertices[i + 1], nV1, planes[face], s)
                    nV4 = ClipSegment(inMesh.vertices[i + 1], nV2, planes[face], s)

                    AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [nV3, nV2, nV1])
                    AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [nV2, nV3, nV4])
                    break
                }

                if v3Out {
                    nV1 = inMesh.vertices[i]
                    nV2 = inMesh.vertices[i + 1]
                    nV3 = ClipSegment(inMesh.vertices[i + 2], nV1, planes[face], s)
                    nV4 = ClipSegment(inMesh.vertices[i + 2], nV2, planes[face], s)
                }

                AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [nV1, nV2, nV3])
                AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [nV4, nV3, nV2])
            case 2:
                // Two vertices lies outside of the plane, perform clipping
                if !v1Out {
                    nV1 = inMesh.vertices[i]
                    nV2 = ClipSegment(nV1, inMesh.vertices[i + 1], planes[face], s)
                    nV3 = ClipSegment(nV1, inMesh.vertices[i + 2], planes[face], s)
                    AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [nV1, nV2, nV3])
                }

                if !v2Out {
                    nV1 = inMesh.vertices[i + 1]
                    nV2 = ClipSegment(nV1, inMesh.vertices[i + 2], planes[face], s)
                    nV3 = ClipSegment(nV1, inMesh.vertices[i], planes[face], s)
                    AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [nV1, nV2, nV3])
                }

                if !v3Out {
                    nV1 = inMesh.vertices[i + 2]
                    nV2 = ClipSegment(nV1, inMesh.vertices[i], planes[face], s)
                    nV3 = ClipSegment(nV1, inMesh.vertices[i + 1], planes[face], s)
                    AddTriangleToMeshBuilder(&meshBuilders[mbIndex], [nV1, nV2, nV3])
                }
            default:
                // The entire face lies outside of the plane, so let's discard the corresponding vertices
                break
            }
        }
    }

    // Now we just need to re-transform the vertices
    var theMesh = meshBuilders[mbIndex]

    if theMesh.vertices.isEmpty {
        // Return a blank mesh as there's nothing to add
        return Mesh()
    }

    // Room for UVs; C allocates a new buffer on every call and only frees the last one
    theMesh.uvs = [Vector2](repeating: Vector2(), count: theMesh.vertices.count)

    for i in 0..<theMesh.vertices.count {
        // Calculate the UVs based on the projected coords
        // They are clipped to (-decalSize .. decalSize) and we want them (0..1)
        theMesh.uvs[i].x = theMesh.vertices[i].x/decalSize + 0.5
        theMesh.uvs[i].y = theMesh.vertices[i].y/decalSize + 0.5

        // Tiny nudge in the normal direction so it renders properly over the mesh
        theMesh.vertices[i].z -= decalOffset

        // From projection space to world space
        theMesh.vertices[i] = Vector3Transform(theMesh.vertices[i], invProj)
    }

    // Decal model data ready, create the mesh and return it
    return BuildMesh(theMesh)
}

// Button UI element
func GuiButton(_ rec: Rectangle, _ label: String) -> Bool {
    var bgColor = Color.gray
    var pressed = false

    if CheckCollisionPointRec(GetMousePosition(), rec) {
        bgColor = Color.lightGray
        if IsMouseButtonPressed(.left) { pressed = true }
    }

    DrawRectangleRec(rec, bgColor)
    DrawRectangleLinesEx(rec, 2.0, .darkGray)

    let fontSize = 10
    let textWidth = MeasureText(label, fontSize)

    DrawText(label, Int(rec.x + rec.width*0.5 - Float(textWidth)*0.5), Int(rec.y + rec.height*0.5 - Float(fontSize)*0.5), fontSize, .darkGray)

    return pressed
}
