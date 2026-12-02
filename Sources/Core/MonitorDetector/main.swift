/*******************************************************************************************
*
*   raylib [core] example - monitor detector
*
*   Example complexity rating: [★☆☆☆] 1/4
*
*   Example originally created with raylib 5.5, last time updated with raylib 5.6
*
*   Example contributed by Maicon Santana (@maiconpintoabreu) and reviewed by Ramon Santamaria (@raysan5)
*
*   Example licensed under an unmodified zlib/libpng license, which is an OSI-certified,
*   BSD-like license that allows static linking with closed source software
*
*   Copyright (c) 2025 Maicon Santana (@maiconpintoabreu)
*
*   Swift port for raylib-swift, from raylib 6.0's examples/core/core_monitor_detector.c.
*   Altered from the original: translated from C to Swift.
*
********************************************************************************************/

import Raylib

let MAX_MONITORS = 10

// Monitor info
struct MonitorInfo {
    var position: Vector2 = Vector2()
    var name: String = ""
    var width: Int = 0
    var height: Int = 0
    var physicalWidth: Int = 0
    var physicalHeight: Int = 0
    var refreshRate: Int = 0
}

// Initialization
//--------------------------------------------------------------------------------------
let screenWidth = 800
let screenHeight = 450

InitWindow(screenWidth, screenHeight, "raylib [core] example - monitor detector")

var monitors = Array(repeating: MonitorInfo(), count: MAX_MONITORS)
var currentMonitorIndex = Int(GetCurrentMonitor())
var monitorCount = 0

SetTargetFPS(60)  // Set our game to run at 60 frames-per-second
//--------------------------------------------------------------------------------------

// Main game loop
while !WindowShouldClose() {  // Detect window close button or ESC key
    // Update
    //----------------------------------------------------------------------------------
    // Variables to find the max x and Y to calculate the scale
    var maxWidth = 1
    var maxHeight = 1

    // Monitor offset is to fix when monitor position x is negative
    var monitorOffsetX = 0

    // Rebuild monitors array every frame
    monitorCount = Int(GetMonitorCount())
    for i in 0..<monitorCount {
        // GetMonitorName() returns a C string, copied here into a Swift String.
        monitors[i] = MonitorInfo(
            position: GetMonitorPosition(i),
            name: GetMonitorName(i).map { String(cString: $0) } ?? "",
            width: GetMonitorWidth(i),
            height: GetMonitorHeight(i),
            physicalWidth: GetMonitorPhysicalWidth(i),
            physicalHeight: GetMonitorPhysicalHeight(i),
            refreshRate: GetMonitorRefreshRate(i)
        )

        if monitors[i].position.x < Float(monitorOffsetX) { monitorOffsetX = -Int(monitors[i].position.x) }

        let width: Int = Int(monitors[i].position.x) + monitors[i].width
        let height: Int = Int(monitors[i].position.y) + monitors[i].height

        if maxWidth < width { maxWidth = width }
        if maxHeight < height { maxHeight = height }
    }

    if IsKeyPressed(.enter) && (monitorCount > 1) {
        currentMonitorIndex += 1

        // Set index to 0 if the last one
        if currentMonitorIndex == monitorCount { currentMonitorIndex = 0 }

        SetWindowMonitor(currentMonitorIndex)  // Move window to currentMonitorIndex
    } else { currentMonitorIndex = Int(GetCurrentMonitor()) }  // Get currentMonitorIndex if manually moved

    var monitorScale: Float = 0.6

    if maxHeight > (maxWidth + monitorOffsetX) { monitorScale *= (Float(screenHeight)/Float(maxHeight)) }
    else { monitorScale *= (Float(screenWidth)/Float(maxWidth + monitorOffsetX)) }
    //----------------------------------------------------------------------------------

    // Draw
    //----------------------------------------------------------------------------------
    BeginDrawing()

        ClearBackground(.rayWhite)

        DrawText("Press [Enter] to move window to next monitor available", 20, 20, 20, .darkGray)

        DrawRectangleLines(20, 60, screenWidth - 40, screenHeight - 100, .darkGray)

        // Draw Monitor Rectangles with information inside
        for i in 0..<monitorCount {
            // Calculate retangle position and size using monitorScale
            let rec: Rectangle = Rectangle(x: (monitors[i].position.x + Float(monitorOffsetX))*monitorScale + 140, y: monitors[i].position.y*monitorScale + 80, width: Float(monitors[i].width)*monitorScale, height: Float(monitors[i].height)*monitorScale)

            // Draw monitor name and information inside the rectangle
            DrawText("[\(i)] \(monitors[i].name)", Int(rec.x) + 10, Int(rec.y) + Int(100*monitorScale), Int(120*monitorScale), .blue)
            DrawText( TextFormat("Resolution: [%ipx x %ipx]\nRefreshRate: [%ihz]\nPhysical Size: [%imm x %imm]\nPosition: %3.0f x %3.0f", Int32(monitors[i].width), Int32(monitors[i].height), Int32(monitors[i].refreshRate), Int32(monitors[i].physicalWidth), Int32(monitors[i].physicalHeight), monitors[i].position.x, monitors[i].position.y), Int(rec.x) + 10, Int(rec.y) + Int(200*monitorScale), Int(120*monitorScale), .darkGray)

            // Highlight current monitor
            if i == currentMonitorIndex {
                DrawRectangleLinesEx(rec, 5, .red)
                let windowPosition = Vector2(x: (GetWindowPosition().x + Float(monitorOffsetX))*monitorScale  + 140, y: GetWindowPosition().y*monitorScale + 80)

                // Draw window position based on monitors
                DrawRectangleV(windowPosition, Vector2(x: Float(screenWidth)*monitorScale, y: Float(screenHeight)*monitorScale), Fade(.green, 0.5))
            } else { DrawRectangleLinesEx(rec, 5, .gray) }
        }

    EndDrawing()
    //----------------------------------------------------------------------------------
}

// De-Initialization
//--------------------------------------------------------------------------------------
CloseWindow()  // Close window and OpenGL context
//--------------------------------------------------------------------------------------
