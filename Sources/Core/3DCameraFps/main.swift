/*******************************************************************************************
*
*   raylib [core] example - 3d camera fps
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.5
*
*   Example contributed by Agnis Aldiņš (@nezvers) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Agnis Aldiņš (@nezvers)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_3d_camera_fps.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

//----------------------------------------------------------------------------------
// Defines and Macros
//----------------------------------------------------------------------------------
// Movement constants
let GRAVITY: Float = 32.0
let MAX_SPEED: Float = 20.0
let CROUCH_SPEED: Float = 5.0
let JUMP_FORCE: Float = 12.0
let MAX_ACCEL: Float = 150.0
// Grounded drag
let FRICTION: Float = 0.86
// Increasing air drag, increases strafing speed
let AIR_DRAG: Float = 0.98
// Responsiveness for turning movement direction to looked direction
let CONTROL: Float = 15.0
let CROUCH_HEIGHT: Float = 0.0
let STAND_HEIGHT: Float = 1.0
let BOTTOM_HEIGHT: Float = 0.5

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Body structure
struct Body {
    var position = Vector3()
    var velocity = Vector3()
    var dir = Vector3()
    var isGrounded = false
}

//----------------------------------------------------------------------------------
// Global Variables Definition
//----------------------------------------------------------------------------------
let sensitivity = Vector2(x: 0.001, y: 0.001)

var player = Body()
var lookRotation = Vector2()
var headTimer: Float = 0.0
var walkLerp: Float = 0.0
var headLerp: Float = STAND_HEIGHT
var lean = Vector2()

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// Top-level variables in main.swift belong to the main actor in Swift 6, so functions that
// use them are marked @MainActor too.

// Update body considering current world state
// C takes a pointer to the body; inout lets the function change the caller's body.
func UpdateBody(_ body: inout Body, _ rot: Float, _ side: Int, _ forward: Int, _ jumpPressed: Bool, _ crouchHold: Bool) {
    var input = Vector2(x: Float(side), y: Float(-forward))

    // Slow down diagonal movement
    // C wraps this in #if defined(NORMALIZE_INPUT). The example defines it as 0, but
    // defined() only checks that the name exists, so this always runs there too.
    if (side != 0) && (forward != 0) { input = Vector2Normalize(input) }

    let delta = GetFrameTime()

    if !body.isGrounded { body.velocity.y -= GRAVITY*delta }

    if body.isGrounded && jumpPressed {
        body.velocity.y = JUMP_FORCE
        body.isGrounded = false

        // Sound can be played at this moment
        //SetSoundPitch(fxJump, 1.0f + (GetRandomValue(-100, 100)*0.001));
        //PlaySound(fxJump);
    }

    let front = Vector3(x: sinf(rot), y: 0.0, z: cosf(rot))
    let right = Vector3(x: cosf(-rot), y: 0.0, z: sinf(-rot))

    let desiredDir = Vector3(x: input.x*right.x + input.y*front.x, y: 0.0, z: input.x*right.z + input.y*front.z)
    body.dir = Vector3Lerp(body.dir, desiredDir, CONTROL*delta)

    let decel = (body.isGrounded ? FRICTION : AIR_DRAG)
    var hvel = Vector3(x: body.velocity.x*decel, y: 0.0, z: body.velocity.z*decel)

    let hvelLength = Vector3Length(hvel)  // Magnitude
    if hvelLength < (MAX_SPEED*0.01) { hvel = Vector3() }

    // This is what creates strafing
    let speed = Vector3DotProduct(hvel, body.dir)

    // Whenever the amount of acceleration to add is clamped by the maximum acceleration constant,
    // a Player can make the speed faster by bringing the direction closer to horizontal velocity angle
    // More info here: https://youtu.be/v3zT3Z5apaM?t=165
    let maxSpeed = (crouchHold ? CROUCH_SPEED : MAX_SPEED)
    let accel = Clamp(maxSpeed - speed, 0.0, MAX_ACCEL*delta)
    hvel.x += body.dir.x*accel
    hvel.z += body.dir.z*accel

    body.velocity.x = hvel.x
    body.velocity.z = hvel.z

    body.position.x += body.velocity.x*delta
    body.position.y += body.velocity.y*delta
    body.position.z += body.velocity.z*delta

    // Fancy collision system against the floor
    if body.position.y <= 0.0 {
        body.position.y = 0.0
        body.velocity.y = 0.0
        body.isGrounded = true  // Enable jumping
    }
}

// Update camera for FPS behaviour
@MainActor
func UpdateCameraFPS(_ camera: inout Camera) {
    let up = Vector3(x: 0.0, y: 1.0, z: 0.0)
    let targetOffset = Vector3(x: 0.0, y: 0.0, z: -1.0)

    // Left and right
    let yaw = Vector3RotateByAxisAngle(targetOffset, up, lookRotation.x)

    // Clamp view up
    var maxAngleUp = Vector3Angle(up, yaw)
    maxAngleUp -= 0.001  // Avoid numerical errors
    if -(lookRotation.y) > maxAngleUp { lookRotation.y = -maxAngleUp }

    // Clamp view down
    var maxAngleDown = Vector3Angle(Vector3Negate(up), yaw)
    maxAngleDown *= -1.0  // Downwards angle is negative
    maxAngleDown += 0.001  // Avoid numerical errors
    if -(lookRotation.y) < maxAngleDown { lookRotation.y = -maxAngleDown }

    // Up and down
    let right = Vector3Normalize(Vector3CrossProduct(yaw, up))

    // Rotate view vector around right axis
    var pitchAngle = -lookRotation.y - lean.y
    pitchAngle = Clamp(pitchAngle, -PI/2 + 0.0001, PI/2 - 0.0001)  // Clamp angle so it doesn't go past straight up or straight down
    let pitch = Vector3RotateByAxisAngle(yaw, right, pitchAngle)

    // Head animation
    // Rotate up direction around forward axis
    let headSin = sinf(headTimer*PI)
    let headCos = cosf(headTimer*PI)
    let stepRotation: Float = 0.01
    camera.up = Vector3RotateByAxisAngle(up, pitch, headSin*stepRotation + lean.x)

    // Camera BOB
    let bobSide: Float = 0.1
    let bobUp: Float = 0.15
    var bobbing = Vector3Scale(right, headSin*bobSide)
    bobbing.y = fabsf(headCos*bobUp)

    camera.position = Vector3Add(camera.position, Vector3Scale(bobbing, walkLerp))
    camera.target = Vector3Add(camera.position, pitch)
}

// Draw game level
func DrawLevel() {
    let floorExtent = 25
    let tileSize: Float = 5.0
    let tileColor1 = Color(r: 150, g: 200, b: 200, a: 255)

    // Floor tiles
    for y in -floorExtent..<floorExtent {
        for x in -floorExtent..<floorExtent {
            // C tests (y & 1) as a boolean; Swift compares with 0.
            if (y & 1 != 0) && (x & 1 != 0) {
                DrawPlane(Vector3(x: Float(x)*tileSize, y: 0.0, z: Float(y)*tileSize), Vector2(x: tileSize, y: tileSize), tileColor1)
            } else if (y & 1 == 0) && (x & 1 == 0) {
                DrawPlane(Vector3(x: Float(x)*tileSize, y: 0.0, z: Float(y)*tileSize), Vector2(x: tileSize, y: tileSize), .lightGray)
            }
        }
    }

    let towerSize = Vector3(x: 16.0, y: 32.0, z: 16.0)
    let towerColor = Color(r: 150, g: 200, b: 200, a: 255)

    var towerPos = Vector3(x: 16.0, y: 16.0, z: 16.0)
    DrawCubeV(towerPos, towerSize, towerColor)
    DrawCubeWiresV(towerPos, towerSize, .darkBlue)

    towerPos.x *= -1
    DrawCubeV(towerPos, towerSize, towerColor)
    DrawCubeWiresV(towerPos, towerSize, .darkBlue)

    towerPos.z *= -1
    DrawCubeV(towerPos, towerSize, towerColor)
    DrawCubeWiresV(towerPos, towerSize, .darkBlue)

    towerPos.x *= -1
    DrawCubeV(towerPos, towerSize, towerColor)
    DrawCubeWiresV(towerPos, towerSize, .darkBlue)

    // Red sun
    DrawSphere(Vector3(x: 300.0, y: 300.0, z: 0.0), 100.0, Color(r: 255, g: 0, b: 0, a: 255))
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - 3d camera fps")

// Initialize camera variables
// NOTE: UpdateCameraFPS() takes care of the rest
var camera = Camera()
camera.fovy = 60.0
camera.projection = .perspective
camera.position = Vector3(
    x: player.position.x,
    y: player.position.y + (BOTTOM_HEIGHT + headLerp),
    z: player.position.z
)

UpdateCameraFPS(&camera)  // Update camera parameters

DisableCursor()  // Limit cursor to relative movement inside the window

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    let mouseDelta = GetMouseDelta()
    lookRotation.x -= mouseDelta.x*sensitivity.x
    lookRotation.y += mouseDelta.y*sensitivity.y

    // C subtracts one bool from another; Swift turns each into 0 or 1 first.
    let sideway = (IsKeyDown(.d) ? 1 : 0) - (IsKeyDown(.a) ? 1 : 0)
    let forward = (IsKeyDown(.w) ? 1 : 0) - (IsKeyDown(.s) ? 1 : 0)
    let crouching = IsKeyDown(.leftControl)
    UpdateBody(&player, lookRotation.x, sideway, forward, IsKeyPressed(.space), crouching)

    let delta = GetFrameTime()
    headLerp = Lerp(headLerp, (crouching ? CROUCH_HEIGHT : STAND_HEIGHT), 20.0*delta)
    camera.position = Vector3(
        x: player.position.x,
        y: player.position.y + (BOTTOM_HEIGHT + headLerp),
        z: player.position.z
    )

    if player.isGrounded && ((forward != 0) || (sideway != 0)) {
        headTimer += delta*3.0
        walkLerp = Lerp(walkLerp, 1.0, 10.0*delta)
        camera.fovy = Lerp(camera.fovy, 55.0, 5.0*delta)
    } else {
        walkLerp = Lerp(walkLerp, 0.0, 10.0*delta)
        camera.fovy = Lerp(camera.fovy, 60.0, 5.0*delta)
    }

    lean.x = Lerp(lean.x, Float(sideway)*0.02, 10.0*delta)
    lean.y = Lerp(lean.y, Float(forward)*0.015, 10.0*delta)

    UpdateCameraFPS(&camera)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        BeginMode3D(camera)
            DrawLevel()
        EndMode3D()

        // Draw info box
        DrawRectangle(5, 5, 330, 75, Fade(.skyBlue, 0.5))
        DrawRectangleLines(5, 5, 330, 75, .blue)

        DrawText("Camera controls:", 15, 15, 10, .black)
        DrawText("- Move keys: W, A, S, D, Space, Left-Ctrl", 15, 30, 10, .black)
        DrawText("- Look around: arrow keys or mouse", 15, 45, 10, .black)
        DrawText(TextFormat("- Velocity Len: (%06.3f)", Vector2Length(Vector2(x: player.velocity.x, y: player.velocity.z))), 15, 60, 10, .black)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
