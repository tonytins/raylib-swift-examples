/*******************************************************************************************
*
*   raylib [models] example - skybox rendering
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
*   Swift port for raylib-swift, from raylib 6.0's examples/models/models_skybox_rendering.c.
*   Altered from the original: translated from C to Swift; resources are found through
*   the example's SwiftPM bundle instead of the working directory; only the desktop
*   (GLSL 330) shaders are included.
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

// C picks 330 on desktop and 100 on Android and the web. raylib-swift builds for desktop
// only, so only the glsl330 shaders are copied.
let GLSL_VERSION = 330

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [models] example - skybox rendering")

// Define the camera to look into our 3d world
var camera = Camera()
camera.position = Vector3(x: 1.0, y: 1.0, z: 1.0)  // Camera position
camera.target = Vector3(x: 4.0, y: 1.0, z: 4.0)  // Camera looking at point
camera.up = Vector3(x: 0.0, y: 1.0, z: 0.0)  // Camera up vector (rotation towards target)
camera.fovy = 45.0  // Camera field-of-view Y
camera.projection = .perspective  // Camera projection type

// Load skybox model
let cube: Mesh = GenMeshCube(1.0, 1.0, 1.0)
let skybox: Model = LoadModelFromMesh(cube)

// Set this to true to use an HDR Texture
// NOTE: raylib must be built with HDR Support for this to work: SUPPORT_FILEFORMAT_HDR
let useHDR = false

// Load skybox shader and set required locations
// NOTE: Some locations are automatically set at shader loading
skybox.materials[0].shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/skybox.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/skybox.fs"))

var environmentMap = Int32(MaterialMapIndex.cubemap.rawValue)
var doGamma: Int32 = useHDR ? 1 : 0
var vflipped: Int32 = useHDR ? 1 : 0
SetShaderValue(skybox.materials[0].shader, GetShaderLocation(skybox.materials[0].shader, "environmentMap"), &environmentMap, .int)
SetShaderValue(skybox.materials[0].shader, GetShaderLocation(skybox.materials[0].shader, "doGamma"), &doGamma, .int)
SetShaderValue(skybox.materials[0].shader, GetShaderLocation(skybox.materials[0].shader, "vflipped"), &vflipped, .int)

// Load cubemap shader and setup required shader locations
let shdrCubemap: Shader = LoadShader(resourcePath("shaders/glsl\(GLSL_VERSION)/cubemap.vs"), resourcePath("shaders/glsl\(GLSL_VERSION)/cubemap.fs"))

var equirectangularMap: Int32 = 0
SetShaderValue(shdrCubemap, GetShaderLocation(shdrCubemap, "equirectangularMap"), &equirectangularMap, .int)

// C keeps the name in a char[256] filled with TextCopy(); a Swift String does the same job
var skyboxFileName = ""

if useHDR {
    skyboxFileName = resourcePath("dresden_square_2k.hdr")

    // Load HDR panorama (sphere) texture
    let panorama: Texture2D = LoadTexture(skyboxFileName)

    // Generate cubemap (texture with 6 quads-cube-mapping) from panorama HDR texture
    // NOTE 1: New texture is generated rendering to texture, shader calculates the sphere->cube coordinates mapping
    // NOTE 2: It seems on some Android devices WebGL, fbo does not properly support a FLOAT-based attachment,
    // despite texture can be successfully created.. so using PIXELFORMAT_UNCOMPRESSED_R8G8B8A8 instead of PIXELFORMAT_UNCOMPRESSED_R32G32B32A32
    skybox.materials[0].maps[Int(MaterialMapIndex.cubemap.rawValue)].texture = GenTextureCubemap(shdrCubemap, panorama, 1024, .uncompressedR8g8b8a8)

    UnloadTexture(panorama)  // Texture not required anymore, cubemap already generated
} else {
    // TODO: WARNING: On PLATFORM_WEB it requires a big amount of memory to process input image
    // and generate the required cubemap image to be passed to rlLoadTextureCubemap()
    let image: Image = LoadImage(resourcePath("skybox.png"))
    skybox.materials[0].maps[Int(MaterialMapIndex.cubemap.rawValue)].texture = LoadTextureCubemap(image, .autoDetect)
    UnloadImage(image)
}

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    UpdateCamera(&camera, .firstPerson)

    // Load new cubemap texture on drag&drop
    if IsFileDropped() {
        let droppedFiles = LoadDroppedFiles()

        if droppedFiles.count == 1 {  // Only support one file dropped
            if IsFileExtension(droppedFiles.paths[0], ".png;.jpg;.hdr;.bmp;.tga") {
                // Unload current cubemap texture to load new one
                UnloadTexture(skybox.materials[0].maps[Int(MaterialMapIndex.cubemap.rawValue)].texture)

                if useHDR {
                    // Load HDR panorama (sphere) texture
                    let panorama: Texture2D = LoadTexture(droppedFiles.paths[0])

                    // Generate cubemap from panorama texture
                    skybox.materials[0].maps[Int(MaterialMapIndex.cubemap.rawValue)].texture = GenTextureCubemap(shdrCubemap, panorama, 1024, .uncompressedR8g8b8a8)

                    UnloadTexture(panorama)  // Texture not required anymore, cubemap already generated
                } else {
                    let image: Image = LoadImage(droppedFiles.paths[0])
                    skybox.materials[0].maps[Int(MaterialMapIndex.cubemap.rawValue)].texture = LoadTextureCubemap(image, .autoDetect)
                    UnloadImage(image)
                }

                skyboxFileName = String(cString: droppedFiles.paths[0]!)
            }
        }

        UnloadDroppedFiles(droppedFiles)  // Unload filepaths from memory
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)

            // We are inside the cube, we need to disable backface culling!
            rlDisableBackfaceCulling()
            rlDisableDepthMask()
                DrawModel(skybox, Vector3(x: 0, y: 0, z: 0), 1.0, .white)
            rlEnableBackfaceCulling()
            rlEnableDepthMask()

            DrawGrid(10, 1.0)

        EndMode3D()

        if useHDR { DrawText("Panorama image from hdrihaven.com: \(String(cString: GetFileName(skyboxFileName)))", 10, GetScreenHeight() - 20, 10, .black) }
        else { DrawText(": \(String(cString: GetFileName(skyboxFileName)))", 10, GetScreenHeight() - 20, 10, .black) }

        DrawFPS(10, 10)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadShader(skybox.materials[0].shader)
UnloadTexture(skybox.materials[0].maps[Int(MaterialMapIndex.cubemap.rawValue)].texture)

UnloadModel(skybox)  // Unload skybox model

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
// Generate cubemap texture from HDR texture
// rlgl has no Swift overloads, so its functions take Int32 and its constants need their raw value
func GenTextureCubemap(_ shader: Shader, _ panorama: Texture2D, _ size: Int, _ format: PixelFormat) -> TextureCubemap {
    var cubemap = TextureCubemap()
    let size = Int32(size)

    rlDisableBackfaceCulling()  // Disable backface culling to render inside the cube

    // STEP 1: Setup framebuffer
    //------------------------------------------------------------------------------------------
    let rbo: UInt32 = rlLoadTextureDepth(size, size, true)
    cubemap.id = rlLoadTextureCubemap(nil, size, Int32(format.rawValue), 1)

    let fbo: UInt32 = rlLoadFramebuffer()
    rlFramebufferAttach(fbo, rbo, Int32(RL_ATTACHMENT_DEPTH.rawValue), Int32(RL_ATTACHMENT_RENDERBUFFER.rawValue), 0)
    rlFramebufferAttach(fbo, cubemap.id, Int32(RL_ATTACHMENT_COLOR_CHANNEL0.rawValue), Int32(RL_ATTACHMENT_CUBEMAP_POSITIVE_X.rawValue), 0)

    // Check if framebuffer is complete with attachments (valid)
    // C's TraceLog() can't be called from Swift
    if rlFramebufferComplete(fbo) { print("INFO: FBO: [ID \(fbo)] Framebuffer object created successfully") }
    //------------------------------------------------------------------------------------------

    // STEP 2: Draw to framebuffer
    //------------------------------------------------------------------------------------------
    // NOTE: Shader is used to convert HDR equirectangular environment map to cubemap equivalent (6 faces)
    rlEnableShader(shader.id)

    // Define projection matrix and send it to shader
    let matFboProjection: Matrix = MatrixPerspective(Double(90.0*DEG2RAD), 1.0, rlGetCullDistanceNear(), rlGetCullDistanceFar())
    rlSetUniformMatrix(shader.locs[Int(ShaderLocationIndex.matrixProjection.rawValue)], matFboProjection)

    // Define view matrix for every side of the cubemap
    let fboViews: [Matrix] = [
        MatrixLookAt(Vector3(x: 0.0, y: 0.0, z: 0.0), Vector3(x: 1.0, y: 0.0, z: 0.0), Vector3(x: 0.0, y: -1.0, z: 0.0)),
        MatrixLookAt(Vector3(x: 0.0, y: 0.0, z: 0.0), Vector3(x: -1.0, y: 0.0, z: 0.0), Vector3(x: 0.0, y: -1.0, z: 0.0)),
        MatrixLookAt(Vector3(x: 0.0, y: 0.0, z: 0.0), Vector3(x: 0.0, y: 1.0, z: 0.0), Vector3(x: 0.0, y: 0.0, z: 1.0)),
        MatrixLookAt(Vector3(x: 0.0, y: 0.0, z: 0.0), Vector3(x: 0.0, y: -1.0, z: 0.0), Vector3(x: 0.0, y: 0.0, z: -1.0)),
        MatrixLookAt(Vector3(x: 0.0, y: 0.0, z: 0.0), Vector3(x: 0.0, y: 0.0, z: 1.0), Vector3(x: 0.0, y: -1.0, z: 0.0)),
        MatrixLookAt(Vector3(x: 0.0, y: 0.0, z: 0.0), Vector3(x: 0.0, y: 0.0, z: -1.0), Vector3(x: 0.0, y: -1.0, z: 0.0)),
    ]

    rlViewport(0, 0, size, size)  // Set viewport to current fbo dimensions

    // Activate and enable texture for drawing to cubemap faces
    rlActiveTextureSlot(0)
    rlEnableTexture(panorama.id)

    for i in 0..<6 {
        // Set the view matrix for the current cube face
        rlSetUniformMatrix(shader.locs[Int(ShaderLocationIndex.matrixView.rawValue)], fboViews[i])

        // Select the current cubemap face attachment for the fbo
        // WARNING: This function by default enables->attach->disables fbo!!!
        rlFramebufferAttach(fbo, cubemap.id, Int32(RL_ATTACHMENT_COLOR_CHANNEL0.rawValue), Int32(RL_ATTACHMENT_CUBEMAP_POSITIVE_X.rawValue) + Int32(i), 0)
        rlEnableFramebuffer(fbo)

        // Load and draw a cube, it uses the current enabled texture
        rlClearScreenBuffers()
        rlLoadDrawCube()

        // ALTERNATIVE: Try to use internal batch system to draw the cube instead of rlLoadDrawCube
        // for some reason this method does not work, maybe due to cube triangles definition? normals pointing out?
        // TODO: Investigate this issue...
        //rlSetTexture(panorama.id); // WARNING: It must be called after enabling current framebuffer if using internal batch system!
        //rlClearScreenBuffers();
        //DrawCubeV(Vector3Zero(), Vector3One(), WHITE);
        //rlDrawRenderBatchActive();
    }
    //------------------------------------------------------------------------------------------

    // STEP 3: Unload framebuffer and reset state
    //------------------------------------------------------------------------------------------
    rlDisableShader()  // Unbind shader
    rlDisableTexture()  // Unbind texture
    rlDisableFramebuffer()  // Unbind framebuffer
    rlUnloadFramebuffer(fbo)  // Unload framebuffer (and automatically attached depth texture/renderbuffer)

    // Reset viewport dimensions to default
    rlViewport(0, 0, rlGetFramebufferWidth(), rlGetFramebufferHeight())
    rlEnableBackfaceCulling()
    //------------------------------------------------------------------------------------------

    cubemap.width = size
    cubemap.height = size
    cubemap.mipmaps = 1
    cubemap.format = format

    return cubemap
}
