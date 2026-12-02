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
`core_basic_window` becomes `basic-window`. Where two categories share a name, the later
one keeps its prefix: `textures_logo_raylib` is `textures-logo-raylib`, next to shapes'
`logo-raylib`. The source is in `Sources/<Category>/<Name>/`.

raylib-swift's [requirements](https://github.com/tonytins/raylib-swift#requirements)
apply: Swift 6.1 or later, and on Linux the X11 and GL development headers.

A few examples depend on the platform or write files:

- `clipboard-image` pastes images on Windows and on Linux under X11. On macOS raylib
  doesn't support clipboard images yet, so pasting logs a warning and nothing appears.
- `mouse-painting` saves `my_amazing_texture_painting.png` into the directory you run it from.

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
| Core | `window-should-close` | [`core_window_should_close.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_window_should_close.c) |
| Core | `window-letterbox` | [`core_window_letterbox.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_window_letterbox.c) |
| Core | `smooth-pixelperfect` | [`core_smooth_pixelperfect.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_smooth_pixelperfect.c) |
| Core | `input-gestures` | [`core_input_gestures.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_gestures.c) |
| Core | `2d-camera-mouse-zoom` | [`core_2d_camera_mouse_zoom.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_2d_camera_mouse_zoom.c) |
| Core | `2d-camera-split-screen` | [`core_2d_camera_split_screen.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_2d_camera_split_screen.c) |
| Core | `3d-camera-split-screen` | [`core_3d_camera_split_screen.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_3d_camera_split_screen.c) |
| Core | `custom-frame-control` | [`core_custom_frame_control.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_custom_frame_control.c) |
| Core | `drop-files` | [`core_drop_files.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_drop_files.c) |
| Core | `2d-camera-platformer` | [`core_2d_camera_platformer.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_2d_camera_platformer.c) |
| Core | `3d-camera-fps` | [`core_3d_camera_fps.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_3d_camera_fps.c) |
| Core | `3d-camera-first-person` | [`core_3d_camera_first_person.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_3d_camera_first_person.c) |
| Core | `input-virtual-controls` | [`core_input_virtual_controls.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_virtual_controls.c) |
| Core | `random-sequence` | [`core_random_sequence.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_random_sequence.c) |
| Core | `monitor-detector` | [`core_monitor_detector.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_monitor_detector.c) |
| Core | `input-actions` | [`core_input_actions.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_actions.c) |
| Core | `undo-redo` | [`core_undo_redo.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_undo_redo.c) |
| Core | `viewport-scaling` | [`core_viewport_scaling.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_viewport_scaling.c) |
| Core | `keyboard-testbed` | [`core_keyboard_testbed.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_keyboard_testbed.c) |
| Core | `input-gestures-testbed` | [`core_input_gestures_testbed.c`](https://github.com/raysan5/raylib/blob/6.0/examples/core/core_input_gestures_testbed.c) |
| Shapes | `basic-shapes` | [`shapes_basic_shapes.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_basic_shapes.c) |
| Shapes | `bouncing-ball` | [`shapes_bouncing_ball.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_bouncing_ball.c) |
| Shapes | `colors-palette` | [`shapes_colors_palette.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_colors_palette.c) |
| Shapes | `collision-area` | [`shapes_collision_area.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_collision_area.c) |
| Shapes | `logo-raylib` | [`shapes_logo_raylib.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_logo_raylib.c) |
| Shapes | `simple-particles` | [`shapes_simple_particles.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_simple_particles.c) |
| Shapes | `lines-bezier` | [`shapes_lines_bezier.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_lines_bezier.c) |
| Shapes | `dashed-line` | [`shapes_dashed_line.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_dashed_line.c) |
| Shapes | `mouse-trail` | [`shapes_mouse_trail.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_mouse_trail.c) |
| Shapes | `rectangle-scaling` | [`shapes_rectangle_scaling.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_rectangle_scaling.c) |
| Shapes | `math-angle-rotation` | [`shapes_math_angle_rotation.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_math_angle_rotation.c) |
| Shapes | `following-eyes` | [`shapes_following_eyes.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_following_eyes.c) |
| Shapes | `vector-angle` | [`shapes_vector_angle.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_vector_angle.c) |
| Shapes | `ellipse-collision` | [`shapes_ellipse_collision.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_ellipse_collision.c) |
| Shapes | `lines-drawing` | [`shapes_lines_drawing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_lines_drawing.c) |
| Shapes | `starfield-effect` | [`shapes_starfield_effect.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_starfield_effect.c) |
| Shapes | `logo-raylib-anim` | [`shapes_logo_raylib_anim.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_logo_raylib_anim.c) |
| Shapes | `double-pendulum` | [`shapes_double_pendulum.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_double_pendulum.c) |
| Shapes | `clock-of-clocks` | [`shapes_clock_of_clocks.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_clock_of_clocks.c) |
| Shapes | `ball-physics` | [`shapes_ball_physics.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_ball_physics.c) |
| Shapes | `bullet-hell` | [`shapes_bullet_hell.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_bullet_hell.c) |
| Shapes | `penrose-tile` | [`shapes_penrose_tile.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_penrose_tile.c) |
| Shapes | `digital-clock` | [`shapes_digital_clock.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shapes/shapes_digital_clock.c) |
| Text | `format-text` | [`text_format_text.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_format_text.c) |
| Text | `input-box` | [`text_input_box.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_input_box.c) |
| Text | `writing-anim` | [`text_writing_anim.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_writing_anim.c) |
| Text | `words-alignment` | [`text_words_alignment.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_words_alignment.c) |
| Text | `rectangle-bounds` | [`text_rectangle_bounds.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_rectangle_bounds.c) |
| Text | `inline-styling` | [`text_inline_styling.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_inline_styling.c) |
| Text | `strings-management` | [`text_strings_management.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_strings_management.c) |
| Text | `font-loading` | [`text_font_loading.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_font_loading.c) |
| Text | `font-spritefont` | [`text_font_spritefont.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_font_spritefont.c) |
| Text | `sprite-fonts` | [`text_sprite_fonts.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_sprite_fonts.c) |
| Text | `font-filters` | [`text_font_filters.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_font_filters.c) |
| Text | `font-sdf` | [`text_font_sdf.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_font_sdf.c) |
| Text | `codepoints-loading` | [`text_codepoints_loading.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_codepoints_loading.c) |
| Text | `unicode-ranges` | [`text_unicode_ranges.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_unicode_ranges.c) |
| Text | `unicode-emojis` | [`text_unicode_emojis.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_unicode_emojis.c) |
| Text | `3d-drawing` | [`text_3d_drawing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/text/text_3d_drawing.c) |
| Textures | `textures-logo-raylib` | [`textures_logo_raylib.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_logo_raylib.c) |
| Textures | `image-loading` | [`textures_image_loading.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_loading.c) |
| Textures | `image-rotate` | [`textures_image_rotate.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_rotate.c) |
| Textures | `to-image` | [`textures_to_image.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_to_image.c) |
| Textures | `srcrec-dstrec` | [`textures_srcrec_dstrec.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_srcrec_dstrec.c) |
| Textures | `sprite-animation` | [`textures_sprite_animation.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_sprite_animation.c) |
| Textures | `background-scrolling` | [`textures_background_scrolling.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_background_scrolling.c) |
| Textures | `blend-modes` | [`textures_blend_modes.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_blend_modes.c) |
| Textures | `bunnymark` | [`textures_bunnymark.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_bunnymark.c) |
| Textures | `image-drawing` | [`textures_image_drawing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_drawing.c) |
| Textures | `image-generation` | [`textures_image_generation.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_generation.c) |
| Textures | `image-channel` | [`textures_image_channel.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_channel.c) |
| Textures | `image-text` | [`textures_image_text.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_text.c) |
| Textures | `image-processing` | [`textures_image_processing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_processing.c) |
| Textures | `image-kernel` | [`textures_image_kernel.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_image_kernel.c) |
| Textures | `npatch-drawing` | [`textures_npatch_drawing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_npatch_drawing.c) |
| Textures | `particles-blending` | [`textures_particles_blending.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_particles_blending.c) |
| Textures | `raw-data` | [`textures_raw_data.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_raw_data.c) |
| Textures | `polygon-drawing` | [`textures_polygon_drawing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_polygon_drawing.c) |
| Textures | `cellular-automata` | [`textures_cellular_automata.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_cellular_automata.c) |
| Textures | `clipboard-image` | [`textures_clipboard_image.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_clipboard_image.c) |
| Textures | `fog-of-war` | [`textures_fog_of_war.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_fog_of_war.c) |
| Textures | `framebuffer-rendering` | [`textures_framebuffer_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_framebuffer_rendering.c) |
| Textures | `gif-player` | [`textures_gif_player.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_gif_player.c) |
| Textures | `magnifying-glass` | [`textures_magnifying_glass.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_magnifying_glass.c) |
| Textures | `mouse-painting` | [`textures_mouse_painting.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_mouse_painting.c) |
| Textures | `screen-buffer` | [`textures_screen_buffer.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_screen_buffer.c) |
| Textures | `sprite-button` | [`textures_sprite_button.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_sprite_button.c) |
| Textures | `sprite-explosion` | [`textures_sprite_explosion.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_sprite_explosion.c) |
| Textures | `sprite-stacking` | [`textures_sprite_stacking.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_sprite_stacking.c) |
| Textures | `textured-curve` | [`textures_textured_curve.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_textured_curve.c) |
| Textures | `tiled-drawing` | [`textures_tiled_drawing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/textures/textures_tiled_drawing.c) |
| Models | `animation-blend-custom` | [`models_animation_blend_custom.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_animation_blend_custom.c) |
| Models | `animation-gpu-skinning` | [`models_animation_gpu_skinning.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_animation_gpu_skinning.c) |
| Models | `basic-voxel` | [`models_basic_voxel.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_basic_voxel.c) |
| Models | `billboard-rendering` | [`models_billboard_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_billboard_rendering.c) |
| Models | `bone-socket` | [`models_bone_socket.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_bone_socket.c) |
| Models | `box-collisions` | [`models_box_collisions.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_box_collisions.c) |
| Models | `cubicmap-rendering` | [`models_cubicmap_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_cubicmap_rendering.c) |
| Models | `decals` | [`models_decals.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_decals.c) |
| Models | `directional-billboard` | [`models_directional_billboard.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_directional_billboard.c) |
| Models | `first-person-maze` | [`models_first_person_maze.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_first_person_maze.c) |
| Models | `geometric-shapes` | [`models_geometric_shapes.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_geometric_shapes.c) |
| Models | `heightmap-rendering` | [`models_heightmap_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_heightmap_rendering.c) |
| Models | `loading` | [`models_loading.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_loading.c) |
| Models | `loading-gltf` | [`models_loading_gltf.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_loading_gltf.c) |
| Models | `loading-iqm` | [`models_loading_iqm.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_loading_iqm.c) |
| Models | `loading-m3d` | [`models_loading_m3d.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_loading_m3d.c) |
| Models | `loading-vox` | [`models_loading_vox.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_loading_vox.c) |
| Models | `mesh-generation` | [`models_mesh_generation.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_mesh_generation.c) |
| Models | `mesh-picking` | [`models_mesh_picking.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_mesh_picking.c) |
| Models | `orthographic-projection` | [`models_orthographic_projection.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_orthographic_projection.c) |
| Models | `point-rendering` | [`models_point_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_point_rendering.c) |
| Models | `rlgl-solar-system` | [`models_rlgl_solar_system.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_rlgl_solar_system.c) |
| Models | `rotating-cube` | [`models_rotating_cube.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_rotating_cube.c) |
| Models | `skybox-rendering` | [`models_skybox_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_skybox_rendering.c) |
| Models | `tesseract-view` | [`models_tesseract_view.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_tesseract_view.c) |
| Models | `textured-cube` | [`models_textured_cube.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_textured_cube.c) |
| Models | `waving-cubes` | [`models_waving_cubes.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_waving_cubes.c) |
| Models | `yaw-pitch-roll` | [`models_yaw_pitch_roll.c`](https://github.com/raysan5/raylib/blob/6.0/examples/models/models_yaw_pitch_roll.c) |
| Shaders | `ascii-rendering` | [`shaders_ascii_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_ascii_rendering.c) |
| Shaders | `basic-lighting` | [`shaders_basic_lighting.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_basic_lighting.c) |
| Shaders | `basic-pbr` | [`shaders_basic_pbr.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_basic_pbr.c) |
| Shaders | `cel-shading` | [`shaders_cel_shading.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_cel_shading.c) |
| Shaders | `custom-uniform` | [`shaders_custom_uniform.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_custom_uniform.c) |
| Shaders | `deferred-rendering` | [`shaders_deferred_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_deferred_rendering.c) |
| Shaders | `depth-rendering` | [`shaders_depth_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_depth_rendering.c) |
| Shaders | `depth-writing` | [`shaders_depth_writing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_depth_writing.c) |
| Shaders | `eratosthenes-sieve` | [`shaders_eratosthenes_sieve.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_eratosthenes_sieve.c) |
| Shaders | `fog-rendering` | [`shaders_fog_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_fog_rendering.c) |
| Shaders | `hot-reloading` | [`shaders_hot_reloading.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_hot_reloading.c) |
| Shaders | `hybrid-rendering` | [`shaders_hybrid_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_hybrid_rendering.c) |
| Shaders | `julia-set` | [`shaders_julia_set.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_julia_set.c) |
| Shaders | `lightmap-rendering` | [`shaders_lightmap_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_lightmap_rendering.c) |
| Shaders | `mandelbrot-set` | [`shaders_mandelbrot_set.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_mandelbrot_set.c) |
| Shaders | `mesh-instancing` | [`shaders_mesh_instancing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_mesh_instancing.c) |
| Shaders | `model-shader` | [`shaders_model_shader.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_model_shader.c) |
| Shaders | `multi-sample2d` | [`shaders_multi_sample2d.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_multi_sample2d.c) |
| Shaders | `normalmap-rendering` | [`shaders_normalmap_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_normalmap_rendering.c) |
| Shaders | `palette-switch` | [`shaders_palette_switch.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_palette_switch.c) |
| Shaders | `postprocessing` | [`shaders_postprocessing.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_postprocessing.c) |
| Shaders | `raymarching-rendering` | [`shaders_raymarching_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_raymarching_rendering.c) |
| Shaders | `rounded-rectangle` | [`shaders_rounded_rectangle.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_rounded_rectangle.c) |
| Shaders | `shadowmap-rendering` | [`shaders_shadowmap_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_shadowmap_rendering.c) |
| Shaders | `shapes-textures` | [`shaders_shapes_textures.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_shapes_textures.c) |
| Shaders | `simple-mask` | [`shaders_simple_mask.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_simple_mask.c) |
| Shaders | `spotlight-rendering` | [`shaders_spotlight_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_spotlight_rendering.c) |
| Shaders | `texture-outline` | [`shaders_texture_outline.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_texture_outline.c) |
| Shaders | `texture-rendering` | [`shaders_texture_rendering.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_texture_rendering.c) |
| Shaders | `texture-tiling` | [`shaders_texture_tiling.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_texture_tiling.c) |
| Shaders | `texture-waves` | [`shaders_texture_waves.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_texture_waves.c) |
| Shaders | `vertex-displacement` | [`shaders_vertex_displacement.c`](https://github.com/raysan5/raylib/blob/6.0/examples/shaders/shaders_vertex_displacement.c) |

## How Swift differs from raylib's C

Most of raylib reads the same in Swift: the functions keep their names, and raylib-swift
adds Swift names for the enums and colors. These are the differences the ports run into,
with an example that shows each one.

| C | Swift | Example |
| --- | --- | --- |
| `KEY_SPACE`, `RAYWHITE` | `.space`, `.rayWhite` in a call; `KeyboardKey.space` elsewhere | `input-keys` |
| `camera.projection = CAMERA_PERSPECTIVE` | `camera.projection = .perspective`: raylib-swift types the struct fields that hold an enum | `3d-camera-mode` |
| An `int` used where a `float` is expected | `Float(screenWidth)`: Swift never converts between number types on its own | `2d-camera`, `collision-area` |
| `if (count%2)` | `if count%2 != 0`: an `int` isn't a boolean | `bouncing-ball`, `colors-palette` |
| `TextFormat("Score: %i", score)` | `"Score: \(score)"`, or raylib-swift's `TextFormat` for formatting interpolation can't do | `delta-time`, `format-text` |
| `TextFormat("%03i", y)` | `TextFormat("%03i", Int32(y))`: `%i` reads a 32-bit C `int`, and Swift's `Int` is 64-bit | `input-mouse-wheel` |
| `TextFormat("%s camera", name)` | Interpolate it into the format, `TextFormat("\(name) camera")`: `%s` needs a C string pointer, not a Swift `String` | `3d-drawing` |
| `char name[10]` with a `'\0'` terminator | `var name = ""`: a Swift `String` passes to raylib as a C string | `input-box` |
| `typedef enum` with `switch` and `break` | A Swift `enum` and an exhaustive `switch`, with no `break` or `default` | `basic-screen-manager` |
| `color.a -= 4` on an `unsigned char` | `color.a &-= 4` where it may go below zero: C wraps, and Swift stops the program | `simple-particles` |
| `cosf(angle*DEG2RAD)` | `cos(angle*DEG2RAD)`, with `import Foundation` for `cos` and `sin`; raylib-swift defines `DEG2RAD` | `simple-particles` |
| `MIN(a, b)`, a macro | `min(a, b)` from the standard library | `window-letterbox` |
| `sizeof(colors)/sizeof(Color)` | `colors.count` | `dashed-line`, `math-angle-rotation` |
| `for (float x = -n; x <= n; x += step)` | `for x in stride(from: -n, through: n, by: step)` | `3d-camera-split-screen` |
| `float dx = 0, dy = 0;` | `var dx: Float = 0, dy: Float = 0`: in Swift the type covers only the first name, and the rest would be `Double` | `following-eyes` |
| `int currentGesture = GetGestureDetected()` | `currentGesture = GetGestureDetected()`, a `Gesture` set of flags | `input-gestures` |
| `int key = GetCharPressed(); while (key > 0) { ...; key = GetCharPressed(); }` | `while let key = GetCharPressed() { ... }`: it returns `Unicode.Scalar?`, `nil` once the queue is empty; `GetKeyPressed()` returns `KeyboardKey?` the same way | `input-box`, `keyboard-testbed` |
| `TextSubtext("raylib", 0, count)` | `String("raylib".prefix(count))`: raylib's text functions return C pointers, and Swift's `String` does the same job | `logo-raylib-anim` |
| `TextCopy(filePaths[i], droppedFiles.paths[i])` | `String(cString: droppedFiles.paths[i]!)`, copied before `UnloadDroppedFiles` frees it | `drop-files` |
| `void UpdatePlayer(Player *player)`, called with `&player` | `func UpdatePlayer(_ player: inout Player)`, called with `&player` | `2d-camera-platformer`, `digital-clock` |
| `static` globals that functions read and write | Top-level `var`s, with `@MainActor` on the functions that use them: Swift 6 puts `main.swift`'s top-level variables on the main actor | `input-actions`, `3d-camera-fps` |
| A `static` local that keeps its value between calls | A global `var` next to the function, since Swift functions have no static locals | `2d-camera-platformer` |
| An array of function pointers | An array of functions, `[(inout Camera2D, ...) -> Void]` | `2d-camera-platformer` |
| `memcmp()` and `memcpy()` on structs | `==` on an `Equatable` struct, and plain assignment | `undo-redo` |
| `localtime(&t)->tm_sec` | `localtime(&t).pointee.tm_sec`, with `import Foundation` | `clock-of-clocks`, `digital-clock` |
| `TraceLog(LOG_INFO, "...", key)` | Not callable: Swift can't call C functions that take `...`. The ports `print()` instead | `keyboard-testbed`, `penrose-tile` |
| A pointer into an array (`TextParticle *tp = &tps[i]`), passed with the array and a count | The element's index: read and write `tps[i]`, and pass the array `inout`. Its `count` replaces the separate count | `strings-management` |
| `LoadFont("resources/pixantiqua.fnt")`, relative to the working directory | `LoadFont(resourcePath("pixantiqua.fnt"))`, where `resourcePath` looks the file up in `Bundle.module`. See [Resources](#resources) | `font-loading` |
| `LoadFontEx(path, 32, 0, 250)`, with `0` for no codepoints | `LoadFontEx(path, 32, nil, 250)`, which calls raylib's `Int32` version: raylib-swift's `Int` version doesn't take `nil` yet | `font-loading`, `font-filters` |
| `#define GLSL_VERSION 330` on desktop, `100` elsewhere | `let GLSL_VERSION = 330`: raylib-swift builds for desktop only, so only the `glsl330` shaders are copied | `font-sdf`, `3d-drawing` |
| `switch` cases that fall through | `fallthrough` at the end of each case that should | `unicode-ranges` |
| `IsKeyPressed(KEY_ZERO)` | `IsKeyPressed(KeyboardKey.zero)`: a bare `.zero` could also be `Int32.zero` for raylib's C version | `unicode-ranges` |
| A pointer into a `calloc`'d array | A Swift array, and an index (or `nil`) in place of the pointer | `simple-particles`, `fog-of-war`, `screen-buffer` |
| `UpdateCamera(&camera, mode)` | The same: pass a `var` with `&` where raylib takes a pointer | `3d-camera-free` |
| `Color *pixels = (Color *)MemAlloc(...)` | `MemAlloc(...)`, then `bindMemory(to: Color.self, capacity:)` to write the pixels as `Color`s; `Image(data:...)` takes the raw pointer | `raw-data` |
| `(NPatchInfo){ source, 0, 0, 0, 0, NPATCH_NINE_PATCH }` | `NPatchInfo(source: ..., left: 0, top: 0, right: 0, bottom: 0, layout: .ninePatch)`, with every field labeled | `npatch-drawing` |
| `blendMode++` on a `BlendMode` | Stepped through its raw value, `BlendMode(rawValue: blendMode.rawValue + 1)!` | `blend-modes` |
| `i = MAX_PARTICLES` to leave a `for` loop | `break` | `particles-blending` |
| `texture.width` in an `int` expression | `Int(texture.width)` or `Float(texture.width)`: a texture's size is `Int32`, and mixing it with `Int` or `Float` doesn't compile | `srcrec-dstrec`, `background-scrolling` |
| `float *kernel` with a separate size | `inout [Float]`, called with `&kernel` | `image-kernel` |
| A `Vector2 *` that points at whichever of several globals is selected | An enum naming the selected one, and a function that changes it | `textured-curve` |
| `int frames; LoadImageAnim(path, &frames)` | `var frames: Int32 = 0`: a C `int *` takes a pointer to an `Int32` | `gif-player`, `loading-gltf` |
| `(unsigned char *)image.data + offset` | `image.data + offset`: the raw pointer adds a byte offset directly | `gif-player` |
| `MatrixPerspective(fovy*DEG2RAD, aspect, near, far)` | `Double(...)` around each argument: raymath takes `double` there, not `float` | `framebuffer-rendering` |
| `model.materials[0].maps[MATERIAL_MAP_DIFFUSE]` | The same, with `let MATERIAL_MAP_DIFFUSE = Int(MaterialMapIndex.albedo.rawValue)` at the top: the C name is a macro for another constant, which Swift can't see | `loading`, `mesh-generation` |
| `GetMouseRay(position, camera)` | `GetScreenToWorldRay(position, camera)`: `GetMouseRay` is a macro for it, kept for older code | `basic-voxel` |
| `TextFormat("%s", anim.name)` on a `char name[32]` | `AnimationName(anim)`, a small helper that reads the bytes up to the first zero: Swift imports a fixed-size C array as a tuple. `BoneName` does the same for bones | `loading-gltf`, `loading-iqm`, `bone-socket` |
| `mesh.vertices = (float *)MemAlloc(...)` | Still `MemAlloc()`, bound to `Float`: raylib frees mesh data itself in `UnloadModel()`, so it can't be a Swift array | `mesh-generation` |
| `#define FLT_MAX ...` | `Float.greatestFiniteMagnitude` | `mesh-picking` |
| `(a == b) + (c == d)`, adding comparisons as ints | Count them: `[a == b, c == d].filter { $0 }.count`. A Swift `Bool` isn't a number | `tesseract-view` |
| `bool voxels[N][N][N]` | Nested arrays, `Array(repeating: Array(repeating: Array(repeating: false, count: N), count: N), count: N)` | `basic-voxel` |
| `rlCheckRenderBatchLimit(n)`, `RL_ATTACHMENT_DEPTH` | `rlCheckRenderBatchLimit(Int32(n))`, `Int32(RL_ATTACHMENT_DEPTH.rawValue)`: rlgl has no `Int` versions or Swift names, so it takes C's types as they are | `rlgl-solar-system`, `skybox-rendering` |
| A long arithmetic expression written out in full | Split it up, here into a small helper function: Swift's type checker gives up on very long expressions that mix literals and functions | `rlgl-solar-system` |
| `#include "rlights.h"` | The parts of `rlights.h` the example uses, ported into its `main.swift`: Swift can't include a C header with code in it | `loading-vox` |
| `for (...; ...; boneCounter++)` with `continue` in the body | `defer { boneCounter += 1 }` at the top of the body, so the count still advances on `continue` | `animation-blend-custom` |
| A builder that grows its own `MemAlloc()` buffers | A struct of Swift arrays, which grow by themselves and need no freeing | `decals` |
| `break` inside an `if` inside a `switch` case | The same: an unlabeled `break` there leaves the `switch`, as in C | `decals` |
| `LoadShader(0, path)` for the default vertex shader | `LoadShader(nil, path)`: the file names are C strings, and `nil` is the null pointer | `ascii-rendering`, `julia-set` |
| `shader.locs[SHADER_LOC_VECTOR_VIEW] = GetShaderLocation(shader, "viewPos")` | `shader.locs[Int(ShaderLocationIndex.vectorView.rawValue)] = Int32(GetShaderLocation(shader, "viewPos"))`, and `Int(shader.locs[...])` to read one back: `locs` is a C `int *` | `basic-lighting`, `basic-pbr` |
| `int` values sent with `SHADER_UNIFORM_INT` | `Int32` values: the shader reads 4 bytes, and Swift's `Int` is 8. A C `bool` sent that way becomes `var enabled: Int32 = light.enabled ? 1 : 0` | `mandelbrot-set`, `normalmap-rendering` |
| `SetShaderValue(shader, loc, &camera.position.x, SHADER_UNIFORM_VEC3)` | `&camera.position`: Swift may pass a pointer to a copy of the one `Float`, so pass the whole `Vector3` | `fog-rendering` |
| `SetShaderValue(shader, loc, (float[4]){ 0.1f, 0.1f, 0.1f, 1.0f }, SHADER_UNIFORM_VEC4)` | `[0.1, 0.1, 0.1, 1.0] as [Float]`: an array passes as a pointer to its elements | `basic-lighting`, `mesh-instancing` |
| `Matrix *transforms = RL_CALLOC(n, sizeof(Matrix))` passed to `DrawMeshInstanced()` | A Swift array of `Matrix`, which needs no freeing | `mesh-instancing` |
| `#if defined(PLATFORM_DESKTOP)` | The desktop branch only, since raylib-swift builds for desktop | `mandelbrot-set` |
| `char posName[32] = "spots[x].pos"; posName[6] = '0' + i;` | `"spots[\(i)].pos"`: interpolation builds the name | `spotlight-rendering` |
| `IsKeyPressed('Z')`, a character for a key | `IsKeyPressed(.z)`: C's character is the same number as `KEY_Z` | `texture-tiling` |
| An `enum` whose values index an array and step with `++` | `Int` constants, `let FX_GRAYSCALE = 0` and so on, so they still index and count | `postprocessing` |
| `static const int palettes[3][24]` sent with `SHADER_UNIFORM_IVEC3` | `[[Int32]]`: each row passes as a pointer to 4-byte ints | `palette-switch` |

## Resources

raylib's examples load files from `resources/`, relative to the working directory, so
they only work when run from their category's folder. Here, an example that loads files
keeps them in a `resources` folder next to its `main.swift`. SwiftPM copies that folder
into the example's bundle, and the example finds each file with `Bundle.module`:

```swift
func resourcePath(_ name: String) -> String {
    guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "resources") else {
        fatalError("Missing resource: resources/\(name) isn't in this example's bundle")
    }
    return url.path
}
```

That works from any directory, including `swift run`, on macOS and Linux, and it's how a
game built on raylib-swift would ship its own files. Each example declares the function
itself, so it stays a single readable file.

The files are copied unchanged from raylib's `examples/<category>/resources` at the tag in
`RAYLIB_VERSION`, and only the ones the example uses. `.gitattributes` stores them byte for byte, so
line-ending settings can't change them. They are **not** covered by this
repository's zlib license: each `resources` folder has a `LICENSE.md` with the rows from
raylib's own license table for those files. Some are freeware fonts rather than open
licenses, redistributed as raylib does.

Some files are less clear-cut, going by raylib's license tables:

- **Unknown license:** `cat.png`, `parrots.png`, `ninepatch_button.png` (textures);
  `skybox.png` (models); `space.png` (shaders)
- **No license yet:** the `.vox` models, which their author hasn't licensed (models)
- **CC-BY-NC, no commercial use:** `scarfy.png`, `fudesumi.png` (textures); the castle and
  turret models and their textures (models); `fudesumi.png`, the barracks and watermill
  models and their textures, and the church model and texture (shaders)
- **Not listed at all:** `fudesumi.raw`, `scarfy_run.gif`, `booth.png`, `road.png`,
  `patterns.png` (textures); `skillbot.png`, `cesium_man.m3d`, `fez.vox`, and `character.obj` with its
  texture, which the example credits to kenney.nl (models); the old car model and textures,
  which basic-pbr credits to Renafox, `plane.glb`, the road and tile textures, and
  `cubicmap_atlas.png` (shaders)

They're copied so the examples run as raylib ships them, and each example's `LICENSE.md`
flags them under **Check before reusing**. Don't reuse them in your own work without
checking their source.

## Adding an example

1. Put the port in `Sources/<Category>/<Name>/main.swift`, starting from the C file at the
   tag in `RAYLIB_VERSION`.
2. Keep raylib's header comment and copyright line, and add a line saying it's a Swift
   port and was altered from the original. The zlib license requires both.
3. Add it to the `examples` list in `Package.swift` and to the table above. If it loads
   files, copy them into its `resources` folder with their `LICENSE.md` rows, and add its
   path to `examplesWithResources`.
4. Build it and run it. Compiling isn't enough: check that it behaves like the original.

## License

zlib, the same as raylib and raylib-swift. See [`LICENSE`](LICENSE). Files in `resources`
folders keep their own licenses; see [Resources](#resources).
