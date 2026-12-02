/*******************************************************************************************
*
*   raylib [core] example - undo redo
*
*   Example complexity rating: [★★★☆] 3/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.6
*
*   Example contributed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_undo_redo.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_UNDO_STATES = 26  // Maximum undo states supported for the ring buffer

let GRID_CELL_SIZE = 24
let MAX_GRID_CELLS_X = 30
let MAX_GRID_CELLS_Y = 13

//----------------------------------------------------------------------------------
// Types and Structures Definition
//----------------------------------------------------------------------------------
// Point struct, like Vector2 but using int
// Equatable lets states be compared with ==, where C compares their bytes with memcmp().
struct Point: Equatable {
    var x = 0
    var y = 0
}

// Player state struct
// NOTE: Contains all player data that needs to be affected by undo/redo
struct PlayerState: Equatable {
    var cell = Point()
    var color = Color.blank
}

//------------------------------------------------------------------------------------
// Module Functions Definition
//------------------------------------------------------------------------------------
// Draw undo system visualization logic
// NOTE: Visualizing the ring buffer array, every square can store a player state
func DrawUndoBuffer(_ position: Vector2, _ firstUndoIndex: Int, _ lastUndoIndex: Int, _ currentUndoIndex: Int, _ slotSize: Int) {
    let x = Int(position.x), y = Int(position.y)

    // Draw index marks
    DrawRectangle(x + 8 + slotSize*currentUndoIndex, y - 10, 8, 8, .red)
    DrawRectangleLines(x + 2 + slotSize*firstUndoIndex, y + 27, 8, 8, .black)
    DrawRectangle(x + 14 + slotSize*lastUndoIndex, y + 27, 8, 8, .black)

    // Draw background gray slots
    for i in 0..<MAX_UNDO_STATES {
        DrawRectangle(x + slotSize*i, y, slotSize, slotSize, .lightGray)
        DrawRectangleLines(x + slotSize*i, y, slotSize, slotSize, .gray)
    }

    // Draw occupied slots: firstUndoIndex --> lastUndoIndex
    if firstUndoIndex <= lastUndoIndex {
        for i in firstUndoIndex..<(lastUndoIndex + 1) {
            DrawRectangle(x + slotSize*i, y, slotSize, slotSize, .skyBlue)
            DrawRectangleLines(x + slotSize*i, y, slotSize, slotSize, .blue)
        }
    } else if lastUndoIndex < firstUndoIndex {
        for i in firstUndoIndex..<MAX_UNDO_STATES {
            DrawRectangle(x + slotSize*i, y, slotSize, slotSize, .skyBlue)
            DrawRectangleLines(x + slotSize*i, y, slotSize, slotSize, .blue)
        }

        for i in 0..<(lastUndoIndex + 1) {
            DrawRectangle(x + slotSize*i, y, slotSize, slotSize, .skyBlue)
            DrawRectangleLines(x + slotSize*i, y, slotSize, slotSize, .blue)
        }
    }

    // Draw occupied slots: firstUndoIndex --> currentUndoIndex
    if firstUndoIndex < currentUndoIndex {
        for i in firstUndoIndex..<currentUndoIndex {
            DrawRectangle(x + slotSize*i, y, slotSize, slotSize, .green)
            DrawRectangleLines(x + slotSize*i, y, slotSize, slotSize, .lime)
        }
    } else if currentUndoIndex < firstUndoIndex {
        for i in firstUndoIndex..<MAX_UNDO_STATES {
            DrawRectangle(x + slotSize*i, y, slotSize, slotSize, .green)
            DrawRectangleLines(x + slotSize*i, y, slotSize, slotSize, .lime)
        }

        for i in 0..<currentUndoIndex {
            DrawRectangle(x + slotSize*i, y, slotSize, slotSize, .green)
            DrawRectangleLines(x + slotSize*i, y, slotSize, slotSize, .lime)
        }
    }

    // Draw current selected UNDO slot
    DrawRectangle(x + slotSize*currentUndoIndex, y, slotSize, slotSize, .gold)
    DrawRectangleLines(x + slotSize*currentUndoIndex, y, slotSize, slotSize, .orange)
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

// We have multiple options to implement an Undo/Redo system
// Probably the most professional one is using the Command pattern to
// define Actions and store those actions into an array as the events happen,
// raylib internal Automation System actually uses a similar approach,
// but in this example we are using another more simple solution,
// just record PlayerState changes when detected, checking for changes every certain frames
// This approach requires more memory and is more performance costly but it is quite simple to implement

InitWindow(screenWidth, screenHeight, "raylib [core] example - undo redo")

// Undo/redo system variables
var currentUndoIndex = 0
var firstUndoIndex = 0
var lastUndoIndex = 0
var undoFrameCounter = 0
let undoInfoPos = Vector2(x: 110, y: 400)

// Init current player state and undo/redo recorded states array
var player = PlayerState()
player.cell = Point(x: 10, y: 10)
player.color = .red

// Init undo buffer to store MAX_UNDO_STATES states, all set to the current state.
// C allocates it with RL_CALLOC and copies the player in with memcpy(); a Swift array of
// structs copies by assignment and frees itself.
var states = Array(repeating: player, count: MAX_UNDO_STATES)

// Grid variables
let gridPosition = Vector2(x: 40, y: 60)
let gridX = Int(gridPosition.x), gridY = Int(gridPosition.y)

SetTargetFPS(60)
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Player movement logic
    if IsKeyPressed(.right) { player.cell.x += 1 }
    else if IsKeyPressed(.left) { player.cell.x -= 1 }
    else if IsKeyPressed(.up) { player.cell.y -= 1 }
    else if IsKeyPressed(.down) { player.cell.y += 1 }

    // Make sure player does not go out of bounds
    if player.cell.x < 0 { player.cell.x = 0 }
    else if player.cell.x >= MAX_GRID_CELLS_X { player.cell.x = MAX_GRID_CELLS_X - 1 }
    if player.cell.y < 0 { player.cell.y = 0 }
    else if player.cell.y >= MAX_GRID_CELLS_Y { player.cell.y = MAX_GRID_CELLS_Y - 1 }

    // Player color change logic
    if IsKeyPressed(.space) {
        player.color.r = UInt8(GetRandomValue(20, 255))
        player.color.g = UInt8(GetRandomValue(20, 220))
        player.color.b = UInt8(GetRandomValue(20, 240))
    }

    // Undo state change logic
    undoFrameCounter += 1

    // Waiting a number of frames before checking if we should store a new state snapshot
    if undoFrameCounter >= 2 {  // Checking every 2 frames
        if states[currentUndoIndex] != player {
            // Move cursor to next available position of the undo ring buffer to record state
            currentUndoIndex += 1
            if currentUndoIndex >= MAX_UNDO_STATES { currentUndoIndex = 0 }
            if currentUndoIndex == firstUndoIndex { firstUndoIndex += 1 }
            if firstUndoIndex >= MAX_UNDO_STATES { firstUndoIndex = 0 }

            states[currentUndoIndex] = player
            lastUndoIndex = currentUndoIndex
        }

        undoFrameCounter = 0
    }

    // Recover previous state from buffer: CTRL+Z
    if IsKeyDown(.leftControl) && IsKeyPressed(.z) {
        if currentUndoIndex != firstUndoIndex {
            currentUndoIndex -= 1
            if currentUndoIndex < 0 { currentUndoIndex = MAX_UNDO_STATES - 1 }

            if states[currentUndoIndex] != player {
                player = states[currentUndoIndex]
            }
        }
    }

    // Recover next state from buffer: CTRL+Y
    if IsKeyDown(.leftControl) && IsKeyPressed(.y) {
        if currentUndoIndex != lastUndoIndex {
            var nextUndoIndex = currentUndoIndex + 1
            if nextUndoIndex >= MAX_UNDO_STATES { nextUndoIndex = 0 }

            if nextUndoIndex != firstUndoIndex {
                currentUndoIndex = nextUndoIndex

                if states[currentUndoIndex] != player {
                    player = states[currentUndoIndex]
                }
            }
        }
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()
        ClearBackground(.rayWhite)

        // Draw controls info
        DrawText("[ARROWS] MOVE PLAYER - [SPACE] CHANGE PLAYER COLOR", 40, 20, 20, .darkGray)

        // Draw player visited cells recorded by undo
        // NOTE: Remember we are using a ring buffer approach so,
        // some cells info could start at the end of the array and end at the beginning
        if lastUndoIndex > firstUndoIndex {
            for i in firstUndoIndex..<currentUndoIndex {
                DrawRectangle(gridX + states[i].cell.x*GRID_CELL_SIZE, gridY + states[i].cell.y*GRID_CELL_SIZE, GRID_CELL_SIZE, GRID_CELL_SIZE, .lightGray)
            }
        } else if firstUndoIndex > lastUndoIndex {
            if (currentUndoIndex < MAX_UNDO_STATES) && (currentUndoIndex > lastUndoIndex) {
                for i in firstUndoIndex..<currentUndoIndex {
                    DrawRectangle(gridX + states[i].cell.x*GRID_CELL_SIZE, gridY + states[i].cell.y*GRID_CELL_SIZE, GRID_CELL_SIZE, GRID_CELL_SIZE, .lightGray)
                }
            } else {
                for i in firstUndoIndex..<MAX_UNDO_STATES {
                    DrawRectangle(gridX + states[i].cell.x*GRID_CELL_SIZE, gridY + states[i].cell.y*GRID_CELL_SIZE, GRID_CELL_SIZE, GRID_CELL_SIZE, .lightGray)
                }
                for i in 0..<currentUndoIndex {
                    DrawRectangle(gridX + states[i].cell.x*GRID_CELL_SIZE, gridY + states[i].cell.y*GRID_CELL_SIZE, GRID_CELL_SIZE, GRID_CELL_SIZE, .lightGray)
                }
            }
        }

        // Draw game grid
        for y in 0...MAX_GRID_CELLS_Y {
            DrawLine(gridX, gridY + y*GRID_CELL_SIZE, gridX + MAX_GRID_CELLS_X*GRID_CELL_SIZE, gridY + y*GRID_CELL_SIZE, .gray)
        }
        for x in 0...MAX_GRID_CELLS_X {
            DrawLine(gridX + x*GRID_CELL_SIZE, gridY, gridX + x*GRID_CELL_SIZE, gridY + MAX_GRID_CELLS_Y*GRID_CELL_SIZE, .gray)
        }

        // Draw player
        DrawRectangle(gridX + player.cell.x*GRID_CELL_SIZE, gridY + player.cell.y*GRID_CELL_SIZE, GRID_CELL_SIZE + 1, GRID_CELL_SIZE + 1, player.color)

        // Draw undo system buffer info
        DrawText("UNDO STATES:", Int(undoInfoPos.x) - 85, Int(undoInfoPos.y) + 9, 10, .darkGray)
        DrawUndoBuffer(undoInfoPos, firstUndoIndex, lastUndoIndex, currentUndoIndex, 24)

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
