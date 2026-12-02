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
apply: Swift 6.0 or later, and on Linux the X11 and GL development headers.

## Examples

| Category | Example | raylib original |
| --- | --- | --- |
| Core | `basic-window` | [`core_basic_window.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_basic_window.c) |
| Core | `delta-time` | [`core_delta_time.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_delta_time.c) |
| Core | `input-keys` | [`core_input_keys.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_keys.c) |
| Core | `input-mouse` | [`core_input_mouse.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_mouse.c) |
| Core | `input-mouse-wheel` | [`core_input_mouse_wheel.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_mouse_wheel.c) |

## Adding an example

1. Put the port in `Sources/<Category>/<Name>/main.swift`, starting from the C file at the
   tag in `RAYLIB_VERSION`.
2. Keep raylib's header comment and copyright line, and add a line saying it's a Swift
   port and was altered from the original. The zlib license requires both.
3. Add it to the `examples` list in `Package.swift` and to the table above.
4. Build it and run it. Compiling isn't enough: check that it behaves like the original.

## License

zlib, the same as raylib and raylib-swift. See [`LICENSE`](LICENSE).
