# raylib-swift-examples

[raylib's examples](https://github.com/raysan5/raylib/tree/master/examples), ported to
Swift with [raylib-swift](https://github.com/tonytins/raylib-swift).

The ports follow raylib's C source as closely as Swift allows: same structure, same
comments, same function names. Where Swift needs something different, a comment says so,
which makes these a quick way to learn where raylib-swift differs from raylib in C.

The ports are made from raylib's examples at the release in [`RAYLIB_VERSION`](RAYLIB_VERSION).

## Running an example

```sh
swift run basic-window
```

Each example runs under raylib's name without its category prefix:
`core_basic_window` becomes `basic-window`. The source is in `Sources/<Category>/<Name>/`.

raylib-swift's [requirements](https://github.com/tonytins/raylib-swift#requirements)
apply: Swift 6.1 or later, and on Linux the X11 and GL development headers.

## Examples

| Category | Example | raylib original |
| --- | --- | --- |
| Core | `basic-window` | [`core_basic_window.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_basic_window.c) |
| Core | `delta-time` | [`core_delta_time.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_delta_time.c) |
| Core | `input-keys` | [`core_input_keys.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_keys.c) |
| Core | `input-mouse` | [`core_input_mouse.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_mouse.c) |
| Core | `input-mouse-wheel` | [`core_input_mouse_wheel.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_mouse_wheel.c) |
| Core | `2d-camera` | [`core_2d_camera.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_2d_camera.c) |
| Core | `3d-camera-free` | [`core_3d_camera_free.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_3d_camera_free.c) |
| Core | `3d-camera-mode` | [`core_3d_camera_mode.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_3d_camera_mode.c) |
| Core | `3d-picking` | [`core_3d_picking.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_3d_picking.c) |
| Core | `basic-screen-manager` | [`core_basic_screen_manager.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_basic_screen_manager.c) |
| Core | `random-values` | [`core_random_values.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_random_values.c) |
| Core | `render-texture` | [`core_render_texture.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_render_texture.c) |
| Core | `scissor-test` | [`core_scissor_test.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_scissor_test.c) |
| Core | `window-flags` | [`core_window_flags.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_window_flags.c) |
| Core | `world-screen` | [`core_world_screen.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_world_screen.c) |
| Shapes | `basic-shapes` | [`shapes_basic_shapes.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_basic_shapes.c) |
| Shapes | `bouncing-ball` | [`shapes_bouncing_ball.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_bouncing_ball.c) |
| Shapes | `colors-palette` | [`shapes_colors_palette.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_colors_palette.c) |
| Shapes | `collision-area` | [`shapes_collision_area.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_collision_area.c) |
| Shapes | `logo-raylib` | [`shapes_logo_raylib.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_logo_raylib.c) |
| Shapes | `simple-particles` | [`shapes_simple_particles.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_simple_particles.c) |
| Text | `format-text` | [`text_format_text.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_format_text.c) |
| Text | `input-box` | [`text_input_box.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_input_box.c) |
| Text | `writing-anim` | [`text_writing_anim.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_writing_anim.c) |

## How Swift differs from raylib's C

Most of raylib reads the same in Swift: the functions keep their names, and raylib-swift
adds Swift names for the enums and colors. These are the differences the ports run into,
with an example that shows each one.

| C | Swift | Example |
| --- | --- | --- |
| `KEY_SPACE`, `RAYWHITE` | `.space`, `.rayWhite` in a call; `KeyboardKey.space` elsewhere | `input-keys` |
| `camera.projection = CAMERA_PERSPECTIVE` | `camera.projection = .perspective`: raylib-swift types the struct fields that hold an enum | `3d-camera-mode` |
| An `int` used where a `float` is expected | `Float(screenWidth)`: Swift never converts between number types on its own | `2d-camera`, `collision-area` |
| `GetScreenWidth()/2 - MeasureText(...)` | `Int(GetScreenWidth())/2 - MeasureText(...)`: `GetScreenWidth()` returns `Int32`, and one call can't mix `Int32` and `Int` | `collision-area` |
| `if (count%2)` | `if count%2 != 0`: an `int` isn't a boolean | `bouncing-ball`, `colors-palette` |
| `TextFormat("Score: %i", score)` | `"Score: \(score)"`, or raylib-swift's `TextFormat` for formatting interpolation can't do | `delta-time`, `format-text` |
| `TextFormat("%03i", y)` | `TextFormat("%03i", Int32(y))`: `%i` reads a 32-bit C `int`, and Swift's `Int` is 64-bit | `input-mouse-wheel` |
| `char name[10]` with a `'\0'` terminator | `var name = ""`: a Swift `String` passes to raylib as a C string | `input-box` |
| `typedef enum` with `switch` and `break` | A Swift `enum` and an exhaustive `switch`, with no `break` or `default` | `basic-screen-manager` |
| `color.a -= 4` on an `unsigned char` | `color.a &-= 4` where it may go below zero: C wraps, and Swift stops the program | `simple-particles` |
| `cosf(angle*DEG2RAD)` | `cos(angle*DEG2RAD)`, with `import Foundation` for `cos` and `sin`; raylib-swift defines `DEG2RAD` | `simple-particles` |
| A pointer into a `calloc`'d array | A Swift array, and an index (or `nil`) in place of the pointer | `simple-particles` |
| `UpdateCamera(&camera, mode)` | The same: pass a `var` with `&` where raylib takes a pointer | `3d-camera-free` |

## Adding an example

1. Put the port in `Sources/<Category>/<Name>/main.swift`, starting from the C file at the
   tag in `RAYLIB_VERSION`.
2. Keep raylib's header comment and copyright line, and add a line saying it's a Swift
   port and was altered from the original. The zlib license requires both.
3. Add it to the `examples` list in `Package.swift` and to the table above.
4. Build it and run it. Compiling isn't enough: check that it behaves like the original.

## License

zlib, the same as raylib and raylib-swift. See [`LICENSE`](LICENSE).
