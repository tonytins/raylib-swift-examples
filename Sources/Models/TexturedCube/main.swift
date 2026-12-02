/*******************************************************************************************
*
*   raylib [models] example - textured cube
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   Example originally created with raylib 4.5, last time updated with raylib 4.5
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2022-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_textured_cube.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory.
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

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - textured cube")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 0.0, y: 10.0, z: 10.0)
camera.target = Vector3(x: 0.0, y: 0.0, z: 0.0)
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)
camera.fovy = 45.0
camera.projection = .perspective

// Load texture to be applied to the cubes sides
var texture: Texture2D = LoadTexture(resourcePath("cubicmap_atlas.png"))

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // TODO: Update your variables here
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            // Draw cube with an applied texture
            DrawCubeTexture(texture, Vector3(x: -2.0, y: 2.0, z: 0.0), 2.0, 4.0, 2.0, .white)

            // Draw cube with an applied texture, but only a defined rectangle piece of the texture
            DrawCubeTextureRec(texture, Rectangle(x: 0.0, y: Float(texture.height)/2.0, width: Float(texture.width)/2.0, height: Float(texture.height)/2.0), Vector3(x: 2.0, y: 1.0, z: 0.0), 2.0, 2.0, 2.0, .white)

            DrawGrid(10, 1.0)  // Draw a grid

        EndMode3D()

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadTexture(texture)  // Unload texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//------------------------------------------------------------------------------------
// Custom Functions Definition
//------------------------------------------------------------------------------------
// Draw cube textured
// NOTE: Cube position is the center position
func DrawCubeTexture(_ texture: Texture2D, _ position: Vector3, _ width: Float, _ height: Float, _ length: Float, _ color: Color) {
    let x: Float = position.x
    let y: Float = position.y
    let z: Float = position.z

    // Set desired texture to be enabled while drawing following vertex data
    rlSetTexture(texture.id)

    // Vertex data transformation can be defined with the commented lines,
    // but in this example we calculate the transformed vertex data directly when calling rlVertex3f()
    //rlPushMatrix();
        // NOTE: Transformation is applied in inverse order (scale -> rotate -> translate)
        //rlTranslatef(2.0f, 0.0f, 0.0f);
        //rlRotatef(45, 0, 1, 0);
        //rlScalef(2.0f, 2.0f, 2.0f);

        rlBegin(RL_QUADS)
            rlColor4ub(color.r, color.g, color.b, color.a)
            // Front Face
            rlNormal3f(0.0, 0.0, 1.0)  // Normal Pointing Towards Viewer
            rlTexCoord2f(0.0, 0.0); rlVertex3f(x - width/2, y - height/2, z + length/2)  // Bottom Left Of The Texture and Quad
            rlTexCoord2f(1.0, 0.0); rlVertex3f(x + width/2, y - height/2, z + length/2)  // Bottom Right Of The Texture and Quad
            rlTexCoord2f(1.0, 1.0); rlVertex3f(x + width/2, y + height/2, z + length/2)  // Top Right Of The Texture and Quad
            rlTexCoord2f(0.0, 1.0); rlVertex3f(x - width/2, y + height/2, z + length/2)  // Top Left Of The Texture and Quad
            // Back Face
            rlNormal3f(0.0, 0.0, -1.0)  // Normal Pointing Away From Viewer
            rlTexCoord2f(1.0, 0.0); rlVertex3f(x - width/2, y - height/2, z - length/2)  // Bottom Right Of The Texture and Quad
            rlTexCoord2f(1.0, 1.0); rlVertex3f(x - width/2, y + height/2, z - length/2)  // Top Right Of The Texture and Quad
            rlTexCoord2f(0.0, 1.0); rlVertex3f(x + width/2, y + height/2, z - length/2)  // Top Left Of The Texture and Quad
            rlTexCoord2f(0.0, 0.0); rlVertex3f(x + width/2, y - height/2, z - length/2)  // Bottom Left Of The Texture and Quad
            // Top Face
            rlNormal3f(0.0, 1.0, 0.0)  // Normal Pointing Up
            rlTexCoord2f(0.0, 1.0); rlVertex3f(x - width/2, y + height/2, z - length/2)  // Top Left Of The Texture and Quad
            rlTexCoord2f(0.0, 0.0); rlVertex3f(x - width/2, y + height/2, z + length/2)  // Bottom Left Of The Texture and Quad
            rlTexCoord2f(1.0, 0.0); rlVertex3f(x + width/2, y + height/2, z + length/2)  // Bottom Right Of The Texture and Quad
            rlTexCoord2f(1.0, 1.0); rlVertex3f(x + width/2, y + height/2, z - length/2)  // Top Right Of The Texture and Quad
            // Bottom Face
            rlNormal3f(0.0, -1.0, 0.0)  // Normal Pointing Down
            rlTexCoord2f(1.0, 1.0); rlVertex3f(x - width/2, y - height/2, z - length/2)  // Top Right Of The Texture and Quad
            rlTexCoord2f(0.0, 1.0); rlVertex3f(x + width/2, y - height/2, z - length/2)  // Top Left Of The Texture and Quad
            rlTexCoord2f(0.0, 0.0); rlVertex3f(x + width/2, y - height/2, z + length/2)  // Bottom Left Of The Texture and Quad
            rlTexCoord2f(1.0, 0.0); rlVertex3f(x - width/2, y - height/2, z + length/2)  // Bottom Right Of The Texture and Quad
            // Right face
            rlNormal3f(1.0, 0.0, 0.0)  // Normal Pointing Right
            rlTexCoord2f(1.0, 0.0); rlVertex3f(x + width/2, y - height/2, z - length/2)  // Bottom Right Of The Texture and Quad
            rlTexCoord2f(1.0, 1.0); rlVertex3f(x + width/2, y + height/2, z - length/2)  // Top Right Of The Texture and Quad
            rlTexCoord2f(0.0, 1.0); rlVertex3f(x + width/2, y + height/2, z + length/2)  // Top Left Of The Texture and Quad
            rlTexCoord2f(0.0, 0.0); rlVertex3f(x + width/2, y - height/2, z + length/2)  // Bottom Left Of The Texture and Quad
            // Left Face
            rlNormal3f(-1.0, 0.0, 0.0)  // Normal Pointing Left
            rlTexCoord2f(0.0, 0.0); rlVertex3f(x - width/2, y - height/2, z - length/2)  // Bottom Left Of The Texture and Quad
            rlTexCoord2f(1.0, 0.0); rlVertex3f(x - width/2, y - height/2, z + length/2)  // Bottom Right Of The Texture and Quad
            rlTexCoord2f(1.0, 1.0); rlVertex3f(x - width/2, y + height/2, z + length/2)  // Top Right Of The Texture and Quad
            rlTexCoord2f(0.0, 1.0); rlVertex3f(x - width/2, y + height/2, z - length/2)  // Top Left Of The Texture and Quad
        rlEnd()
    //rlPopMatrix();

    rlSetTexture(0)
}

// Draw cube with texture piece applied to all faces
func DrawCubeTextureRec(_ texture: Texture2D, _ source: Rectangle, _ position: Vector3, _ width: Float, _ height: Float, _ length: Float, _ color: Color) {
    let x: Float = position.x
    let y: Float = position.y
    let z: Float = position.z
    let texWidth: Float = Float(texture.width)
    let texHeight: Float = Float(texture.height)

    // Set desired texture to be enabled while drawing following vertex data
    rlSetTexture(texture.id)

    // We calculate the normalized texture coordinates for the desired texture-source-rectangle
    // It means converting from (tex.width, tex.height) coordinates to [0.0f, 1.0f] equivalent
    rlBegin(RL_QUADS)
        rlColor4ub(color.r, color.g, color.b, color.a)

        // Front face
        rlNormal3f(0.0, 0.0, 1.0)
        rlTexCoord2f(source.x/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x - width/2, y - height/2, z + length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x + width/2, y - height/2, z + length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, source.y/texHeight)
        rlVertex3f(x + width/2, y + height/2, z + length/2)
        rlTexCoord2f(source.x/texWidth, source.y/texHeight)
        rlVertex3f(x - width/2, y + height/2, z + length/2)

        // Back face
        rlNormal3f(0.0, 0.0, -1.0)
        rlTexCoord2f((source.x + source.width)/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x - width/2, y - height/2, z - length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, source.y/texHeight)
        rlVertex3f(x - width/2, y + height/2, z - length/2)
        rlTexCoord2f(source.x/texWidth, source.y/texHeight)
        rlVertex3f(x + width/2, y + height/2, z - length/2)
        rlTexCoord2f(source.x/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x + width/2, y - height/2, z - length/2)

        // Top face
        rlNormal3f(0.0, 1.0, 0.0)
        rlTexCoord2f(source.x/texWidth, source.y/texHeight)
        rlVertex3f(x - width/2, y + height/2, z - length/2)
        rlTexCoord2f(source.x/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x - width/2, y + height/2, z + length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x + width/2, y + height/2, z + length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, source.y/texHeight)
        rlVertex3f(x + width/2, y + height/2, z - length/2)

        // Bottom face
        rlNormal3f(0.0, -1.0, 0.0)
        rlTexCoord2f((source.x + source.width)/texWidth, source.y/texHeight)
        rlVertex3f(x - width/2, y - height/2, z - length/2)
        rlTexCoord2f(source.x/texWidth, source.y/texHeight)
        rlVertex3f(x + width/2, y - height/2, z - length/2)
        rlTexCoord2f(source.x/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x + width/2, y - height/2, z + length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x - width/2, y - height/2, z + length/2)

        // Right face
        rlNormal3f(1.0, 0.0, 0.0)
        rlTexCoord2f((source.x + source.width)/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x + width/2, y - height/2, z - length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, source.y/texHeight)
        rlVertex3f(x + width/2, y + height/2, z - length/2)
        rlTexCoord2f(source.x/texWidth, source.y/texHeight)
        rlVertex3f(x + width/2, y + height/2, z + length/2)
        rlTexCoord2f(source.x/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x + width/2, y - height/2, z + length/2)

        // Left face
        rlNormal3f(-1.0, 0.0, 0.0)
        rlTexCoord2f(source.x/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x - width/2, y - height/2, z - length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, (source.y + source.height)/texHeight)
        rlVertex3f(x - width/2, y - height/2, z + length/2)
        rlTexCoord2f((source.x + source.width)/texWidth, source.y/texHeight)
        rlVertex3f(x - width/2, y + height/2, z + length/2)
        rlTexCoord2f(source.x/texWidth, source.y/texHeight)
        rlVertex3f(x - width/2, y + height/2, z - length/2)

    rlEnd()

    rlSetTexture(0)
}
