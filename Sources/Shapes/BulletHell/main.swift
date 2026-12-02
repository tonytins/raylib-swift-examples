/*******************************************************************************************
*
*   raylib [shapes] example - bullet hell
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 5.6, last time updated with raylib 5.6
*
*   Example contributed by Zero (@zerohorsepower) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Zero (@zerohorsepower)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/shapes/shapes_bullet_hell.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_BULLETS = 500000  // Max bullets to be processed

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
struct Bullet {
    var position: Vector2 = Vector2()  // Bullet position on screen
    var acceleration: Vector2 = Vector2()  // Amount of pixels to be incremented to position every frame
    var disabled: Bool = false  // Skip processing and draw case out of screen
    var color: Color = Color()  // Bullet color
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [shapes] example - bullet hell")

// Bullets definition
// C allocates the bullets with RL_CALLOC and frees them with RL_FREE. A Swift array owns its
// storage, so there's nothing to free.
var bullets = Array(repeating: Bullet(), count: MAX_BULLETS)  // Bullets array
var bulletCount = 0
var bulletDisabledCount = 0  // Used to calculate how many bullets are on screen
let bulletRadius = 10
var bulletSpeed: Float = 3.0
var bulletRows = 6
let bulletColor: [Color] = [.red, .blue]

// Spawner variables
var baseDirection: Float = 0
var angleIncrement = 5  // After spawn all bullet rows, increment this value on the baseDirection for next the frame
var spawnCooldown: Float = 2
var spawnCooldownTimer: Float = spawnCooldown

// Magic circle
var magicCircleRotation: Float = 0

// Used on performance drawing
let bulletTexture = LoadRenderTexture(24, 24)

// Draw circle to bullet texture, then draw bullet using DrawTexture()
// NOTE: This is done to improve the performance, since DrawCircle() is very slow
BeginTextureMode(bulletTexture)
    DrawCircle(12, 12, Float(bulletRadius), .white)
    DrawCircleLines(12, 12, Float(bulletRadius), .black)
EndTextureMode()

var drawInPerformanceMode = true  // Switch between DrawCircle() and DrawTexture()

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Reset the bullet index
    // New bullets will replace the old ones that are already disabled due to out-of-screen
    if bulletCount >= MAX_BULLETS {
        bulletCount = 0
        bulletDisabledCount = 0
    }

    spawnCooldownTimer -= 1
    if spawnCooldownTimer < 0 {
        spawnCooldownTimer = spawnCooldown

        // Spawn bullets
        let degreesPerRow: Float = 360.0/Float(bulletRows)
        for row in 0..<bulletRows {
            if bulletCount < MAX_BULLETS {
                bullets[bulletCount].position = Vector2(x: Float(screenWidth)/2, y: Float(screenHeight)/2)
                bullets[bulletCount].disabled = false
                bullets[bulletCount].color = bulletColor[row%2]

                let bulletDirection: Float = baseDirection + (degreesPerRow*Float(row))

                // Bullet speed*bullet direction, this will determine how much pixels will be incremented/decremented
                // from the bullet position every frame. Since the bullets doesn't change its direction and speed,
                // only need to calculate it at the spawning time
                // 0 degrees = right, 90 degrees = down, 180 degrees = left and 270 degrees = up, basically clockwise
                // Case you want it to be anti-clockwise, add "* -1" at the y acceleration
                bullets[bulletCount].acceleration = Vector2(x: bulletSpeed*cosf(bulletDirection*DEG2RAD), y: bulletSpeed*sinf(bulletDirection*DEG2RAD))

                bulletCount += 1
            }
        }

        baseDirection += Float(angleIncrement)
    }

    // Update bullets position based on its acceleration
    for i in 0..<bulletCount {
        // Only update bullet if inside the screen
        if !bullets[i].disabled {
            bullets[i].position.x += bullets[i].acceleration.x
            bullets[i].position.y += bullets[i].acceleration.y

            // Disable bullet if out of screen
            if (bullets[i].position.x < Float(-bulletRadius*2)) || (bullets[i].position.x > Float(screenWidth + bulletRadius*2)) || (bullets[i].position.y < Float(-bulletRadius*2)) || (bullets[i].position.y > Float(screenHeight + bulletRadius*2)) {
                bullets[i].disabled = true
                bulletDisabledCount += 1
            }
        }
    }

    // Input logic
    if (IsKeyPressed(.right) || IsKeyPressed(.d)) && (bulletRows < 359) { bulletRows += 1 }
    if (IsKeyPressed(.left) || IsKeyPressed(.a)) && (bulletRows > 1) { bulletRows -= 1 }
    if IsKeyPressed(.up) || IsKeyPressed(.w) { bulletSpeed += 0.25 }
    if (IsKeyPressed(.down) || IsKeyPressed(.s)) && (bulletSpeed > 0.50) { bulletSpeed -= 0.25 }
    if IsKeyPressed(.z) && (spawnCooldown > 1) { spawnCooldown -= 1 }
    if IsKeyPressed(.x) { spawnCooldown += 1 }
    if IsKeyPressed(.enter) { drawInPerformanceMode = !drawInPerformanceMode }

    if IsKeyDown(.space) {
        angleIncrement += 1
        angleIncrement %= 360
    }

    if IsKeyPressed(.c) {
        bulletCount = 0
        bulletDisabledCount = 0
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.rayWhite)

        // Draw magic circle
        magicCircleRotation += 1
        DrawRectanglePro(Rectangle(x: Float(screenWidth)/2, y: Float(screenHeight)/2, width: 120, height: 120), Vector2(x: 60.0, y: 60.0), magicCircleRotation, .purple)
        DrawRectanglePro(Rectangle(x: Float(screenWidth)/2, y: Float(screenHeight)/2, width: 120, height: 120), Vector2(x: 60.0, y: 60.0), magicCircleRotation + 45, .purple)
        DrawCircleLines(screenWidth/2, screenHeight/2, 70, .black)
        DrawCircleLines(screenWidth/2, screenHeight/2, 50, .black)
        DrawCircleLines(screenWidth/2, screenHeight/2, 30, .black)

        // Draw bullets
        if drawInPerformanceMode {
            // Draw bullets using pre-rendered texture containing circle
            for i in 0..<bulletCount {
                // Do not draw disabled bullets (out of screen)
                if !bullets[i].disabled {
                    DrawTexture(bulletTexture.texture, Int(bullets[i].position.x - Float(bulletTexture.texture.width)*0.5), Int(bullets[i].position.y - Float(bulletTexture.texture.height)*0.5), bullets[i].color)
                }
            }
        } else {
            // Draw bullets using DrawCircle(), less performant
            for i in 0..<bulletCount {
                // Do not draw disabled bullets (out of screen)
                if !bullets[i].disabled {
                    DrawCircleV(bullets[i].position, Float(bulletRadius), bullets[i].color)
                    DrawCircleLinesV(bullets[i].position, Float(bulletRadius), .black)
                }
            }
        }

        // Draw UI
        DrawRectangle(10, 10, 280, 150, Color(r: 0, g: 0, b: 0, a: 200))
        DrawText("Controls:", 20, 20, 10, .lightGray)
        DrawText("- Right/Left or A/D: Change rows number", 40, 40, 10, .lightGray)
        DrawText("- Up/Down or W/S: Change bullet speed", 40, 60, 10, .lightGray)
        DrawText("- Z or X: Change spawn cooldown", 40, 80, 10, .lightGray)
        DrawText("- Space (Hold): Change the angle increment", 40, 100, 10, .lightGray)
        DrawText("- Enter: Switch draw method (Performance)", 40, 120, 10, .lightGray)
        DrawText("- C: Clear bullets", 40, 140, 10, .lightGray)

        DrawRectangle(610, 10, 170, 30, Color(r: 0, g: 0, b: 0, a: 200))
        if drawInPerformanceMode { DrawText("Draw method: DrawTexture(*)", 620, 20, 10, .green) }
        else { DrawText("Draw method: DrawCircle(*)", 620, 20, 10, .red) }

        DrawRectangle(135, 410, 530, 30, Color(r: 0, g: 0, b: 0, a: 200))
        DrawText(TextFormat("[ FPS: %d, Bullets: %d, Rows: %d, Bullet speed: %.2f, Angle increment per frame: %d, Cooldown: %.0f ]", Int32(GetFPS()), Int32(bulletCount - bulletDisabledCount), Int32(bulletRows), bulletSpeed, Int32(angleIncrement), spawnCooldown), 155, 420, 10, .green)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
UnloadRenderTexture(bulletTexture)  // Unload bullet texture

CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
