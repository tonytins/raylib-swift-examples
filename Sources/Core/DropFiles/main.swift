/*******************************************************************************************
*
*   raylib [core] example - drop files
*
*   Example complexity rating: [★★☆☆] 2/4
*
*   NOTE: This example only works on platforms that support drag & drop (Windows, Linux, OSX, Html5?)
*
*   Example originally created with raylib 1.3, last time updated with raylib 4.2
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2015-2025 Ramon Santamaria (@raysan5)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_drop_files.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_FILEPATH_RECORDED = 4096

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - drop files")

// We will register a maximum of filepaths. C allocates a fixed buffer for every path up front
// and frees them at the end; a Swift array of strings grows as files arrive and frees itself.
var filePaths: [String] = []

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    if IsFileDropped() {
        let droppedFiles = LoadDroppedFiles()

        // paths is a C array of C strings, so each one is copied into a Swift String
        // before UnloadDroppedFiles() frees them. raylib fills every entry below count.
        for i in 0..<Int(droppedFiles.count) where filePaths.count < MAX_FILEPATH_RECORDED - 1 {
            filePaths.append(String(cString: droppedFiles.paths[i]!))
        }

        UnloadDroppedFiles(droppedFiles)  // Unload filepaths from memory
    }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        if filePaths.isEmpty { DrawText("Drop your files to this window!", 100, 40, 20, .darkGray) }
        else {
            DrawText("Dropped files:", 100, 40, 20, .darkGray)

            for i in 0..<filePaths.count {
                if i%2 == 0 { DrawRectangle(0, 85 + 40*i, screenWidth, 40, Fade(.lightGray, 0.5)) }
                else { DrawRectangle(0, 85 + 40*i, screenWidth, 40, Fade(.lightGray, 0.3)) }

                DrawText(filePaths[i], 120, 100 + 40*i, 10, .gray)
            }

            DrawText("Drop new files...", 100, 110 + 40*filePaths.count, 20, .darkGray)
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
