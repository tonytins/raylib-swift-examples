/*******************************************************************************************
*
*   raylib [core] example - 2d camera platformer
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 2.5, last time updated with raylib 3.0
*
*   Example contributed by arvyy (@arvyy) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2019-2025 arvyy (@arvyy)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_2d_camera_platformer.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let G: Float = 400
let PLAYER_JUMP_SPD: Float = 350.0
let PLAYER_HOR_SPD: Float = 200.0

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
struct Player {
    var position = Vector2()
    var speed: Float = 0
    var canJump = false
}

struct EnvItem {
    var rect: Rectangle
    var blocking: Bool  // An int used as a boolean in C
    var color: Color
}

//----------------------------------------------------------------------------------
// Module Functions Definition
//----------------------------------------------------------------------------------
// C passes each array with its length. A Swift array knows its own count, so the length
// parameters are gone. The camera functions take the player by value, since they only
// read it, and the camera as inout, since they change it.

func UpdatePlayer(_ player: inout Player, _ envItems: [EnvItem], _ delta: Float) {
    if IsKeyDown(.left) { player.position.x -= PLAYER_HOR_SPD*delta }
    if IsKeyDown(.right) { player.position.x += PLAYER_HOR_SPD*delta }
    if IsKeyDown(.space) && player.canJump {
        player.speed = -PLAYER_JUMP_SPD
        player.canJump = false
    }

    var hitObstacle = false
    for ei in envItems {
        let p = player.position
        if ei.blocking &&
            ei.rect.x <= p.x &&
            ei.rect.x + ei.rect.width >= p.x &&
            ei.rect.y >= p.y &&
            ei.rect.y <= p.y + player.speed*delta {
            hitObstacle = true
            player.speed = 0.0
            player.position.y = ei.rect.y
            break
        }
    }

    if !hitObstacle {
        player.position.y += player.speed*delta
        player.speed += G*delta
        player.canJump = false
    } else { player.canJump = true }
}

func UpdateCameraCenter(_ camera: inout Camera2D, _ player: Player, _ envItems: [EnvItem], _ delta: Float, _ width: Int, _ height: Int) {
    camera.offset = Vector2(x: Float(width)/2.0, y: Float(height)/2.0)
    camera.target = player.position
}

func UpdateCameraCenterInsideMap(_ camera: inout Camera2D, _ player: Player, _ envItems: [EnvItem], _ delta: Float, _ width: Int, _ height: Int) {
    camera.target = player.position
    camera.offset = Vector2(x: Float(width)/2.0, y: Float(height)/2.0)
    var minX: Float = 1000, minY: Float = 1000, maxX: Float = -1000, maxY: Float = -1000

    for ei in envItems {
        minX = min(ei.rect.x, minX)
        maxX = max(ei.rect.x + ei.rect.width, maxX)
        minY = min(ei.rect.y, minY)
        maxY = max(ei.rect.y + ei.rect.height, maxY)
    }

    let max = GetWorldToScreen2D(Vector2(x: maxX, y: maxY), camera)
    let min = GetWorldToScreen2D(Vector2(x: minX, y: minY), camera)

    if max.x < Float(width) { camera.offset.x = Float(width) - (max.x - Float(width)/2) }
    if max.y < Float(height) { camera.offset.y = Float(height) - (max.y - Float(height)/2) }
    if min.x > 0 { camera.offset.x = Float(width)/2 - min.x }
    if min.y > 0 { camera.offset.y = Float(height)/2 - min.y }
}

func UpdateCameraCenterSmoothFollow(_ camera: inout Camera2D, _ player: Player, _ envItems: [EnvItem], _ delta: Float, _ width: Int, _ height: Int) {
    // C's static locals here never change, so they're plain constants.
    let minSpeed: Float = 30
    let minEffectLength: Float = 10
    let fractionSpeed: Float = 0.8

    camera.offset = Vector2(x: Float(width)/2.0, y: Float(height)/2.0)
    let diff = Vector2Subtract(player.position, camera.target)
    let length = Vector2Length(diff)

    if length > minEffectLength {
        let speed = max(fractionSpeed*length, minSpeed)
        camera.target = Vector2Add(camera.target, Vector2Scale(diff, speed*delta/length))
    }
}

// C keeps this state in static locals, which live between calls. Swift functions have no
// static locals, so they're globals. Top-level variables belong to the main actor in
// Swift 6, so the function that uses them is @MainActor too.
var eveningOut = false
var evenOutTarget: Float = 0

@MainActor
func UpdateCameraEvenOutOnLanding(_ camera: inout Camera2D, _ player: Player, _ envItems: [EnvItem], _ delta: Float, _ width: Int, _ height: Int) {
    let evenOutSpeed: Float = 700

    camera.offset = Vector2(x: Float(width)/2.0, y: Float(height)/2.0)
    camera.target.x = player.position.x

    if eveningOut {
        if evenOutTarget > camera.target.y {
            camera.target.y += evenOutSpeed*delta

            if camera.target.y > evenOutTarget {
                camera.target.y = evenOutTarget
                eveningOut = false
            }
        } else {
            camera.target.y -= evenOutSpeed*delta

            if camera.target.y < evenOutTarget {
                camera.target.y = evenOutTarget
                eveningOut = false
            }
        }
    } else {
        if player.canJump && (player.speed == 0) && (player.position.y != camera.target.y) {
            eveningOut = true
            evenOutTarget = player.position.y
        }
    }
}

func UpdateCameraPlayerBoundsPush(_ camera: inout Camera2D, _ player: Player, _ envItems: [EnvItem], _ delta: Float, _ width: Int, _ height: Int) {
    let bbox = Vector2(x: 0.2, y: 0.2)

    let bboxWorldMin = GetScreenToWorld2D(Vector2(x: (1 - bbox.x)*0.5*Float(width), y: (1 - bbox.y)*0.5*Float(height)), camera)
    let bboxWorldMax = GetScreenToWorld2D(Vector2(x: (1 + bbox.x)*0.5*Float(width), y: (1 + bbox.y)*0.5*Float(height)), camera)
    camera.offset = Vector2(x: (1 - bbox.x)*0.5*Float(width), y: (1 - bbox.y)*0.5*Float(height))

    if player.position.x < bboxWorldMin.x { camera.target.x = player.position.x }
    if player.position.y < bboxWorldMin.y { camera.target.y = player.position.y }
    if player.position.x > bboxWorldMax.x { camera.target.x = bboxWorldMin.x + (player.position.x - bboxWorldMax.x) }
    if player.position.y > bboxWorldMax.y { camera.target.y = bboxWorldMin.y + (player.position.y - bboxWorldMax.y) }
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - 2d camera platformer")

var player = Player()
player.position = Vector2(x: 400, y: 280)
player.speed = 0
player.canJump = false
let envItems = [
    EnvItem(rect: Rectangle(x: 0, y: 0, width: 1000, height: 400), blocking: false, color: .lightGray),
    EnvItem(rect: Rectangle(x: 0, y: 400, width: 1000, height: 200), blocking: true, color: .gray),
    EnvItem(rect: Rectangle(x: 300, y: 200, width: 400, height: 10), blocking: true, color: .gray),
    EnvItem(rect: Rectangle(x: 250, y: 300, width: 100, height: 10), blocking: true, color: .gray),
    EnvItem(rect: Rectangle(x: 650, y: 300, width: 100, height: 10), blocking: true, color: .gray),
]

var camera = Camera2D()
camera.target = player.position
camera.offset = Vector2(x: Float(screenWidth)/2.0, y: Float(screenHeight)/2.0)
camera.rotation = 0.0
camera.zoom = 1.0

// Store the multiple update camera functions. C keeps an array of function pointers;
// Swift functions are values, so an array of them works the same way.
let cameraUpdaters: [@MainActor (inout Camera2D, Player, [EnvItem], Float, Int, Int) -> Void] = [
    UpdateCameraCenter,
    UpdateCameraCenterInsideMap,
    UpdateCameraCenterSmoothFollow,
    UpdateCameraEvenOutOnLanding,
    UpdateCameraPlayerBoundsPush,
]

var cameraOption = 0

let cameraDescriptions = [
    "Follow player center",
    "Follow player center, but clamp to map edges",
    "Follow player center; smoothed",
    "Follow player center horizontally; update player center vertically after landing",
    "Player push camera on getting too close to screen edge",
]

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {
    // Update
    //----------------------------------------------------------------------------------
    let deltaTime = GetFrameTime()

    UpdatePlayer(&player, envItems, deltaTime)

    camera.zoom += (GetMouseWheelMove()*0.05)

    if camera.zoom > 3.0 { camera.zoom = 3.0 }
    else if camera.zoom < 0.25 { camera.zoom = 0.25 }

    if IsKeyPressed(.r) {
        camera.zoom = 1.0
        player.position = Vector2(x: 400, y: 280)
    }

    if IsKeyPressed(.c) { cameraOption = (cameraOption + 1)%cameraUpdaters.count }

    // Call update camera function by its index
    cameraUpdaters[cameraOption](&camera, player, envItems, deltaTime, screenWidth, screenHeight)
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.lightGray)

        BeginMode2D(camera)

            for item in envItems { DrawRectangleRec(item.rect, item.color) }

            let playerRect = Rectangle(x: player.position.x - 20, y: player.position.y - 40, width: 40.0, height: 40.0)
            DrawRectangleRec(playerRect, .red)

            DrawCircleV(player.position, 5.0, .gold)

        EndMode2D()

        DrawText("Controls:", 20, 20, 10, .black)
        DrawText("- Right/Left to move", 40, 40, 10, .darkGray)
        DrawText("- Space to jump", 40, 60, 10, .darkGray)
        DrawText("- Mouse Wheel to Zoom in-out", 40, 80, 10, .darkGray)
        DrawText("- R to reset position + zoom", 40, 100, 10, .darkGray)
        DrawText("- C to change camera mode", 40, 120, 10, .darkGray)
        DrawText("Current camera mode:", 20, 140, 10, .black)
        DrawText(cameraDescriptions[cameraOption], 40, 160, 10, .darkGray)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
