package main

import wl    "vendor/wayland"
import       "core:c/libc"
import       "core:c"
import       "vendor/olivec"
import       "core:math"
import       "core:sys/posix"
import       "vendor/wayland/xdg"
import       "vendor/wayland/wp"

Colors :: enum u32 {
    RED         = 0xFFFF0000,
    GREEN       = 0xFF00FF00,
    BLUE        = 0xFF0000FF,
    YELLOW      = 0xFFFFFF00,
    BLACK       = 0xFF000000,
    WHITE       = 0xFFFFFFFF,
    BLACK_WY    = 0xFF181818,
    GRAY        = 0xFFEEEEEE,
    SLURP_COLOR = 0x40FFFFFF,
}

premultiply_hex_with_alpha :: proc "c" (hex: u32, alpha: f32) -> [4]u32 {
    a := cast(u32)(math.clamp(alpha, 0.0, 1.0) * 255.0 + 0.5)
    rgb := [3]u32{(hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF}
    rgb = ((rgb * a) + 127) / 0xFF
    return [4]u32{a, rgb.r, rgb.g, rgb.b}
}

argb_to_hex :: proc "c" (argb: [4]u32) -> u32 {
    return ((argb.a & 0xFF) << 24) |
           ((argb.r & 0xFF) << 16) |
           ((argb.g & 0xFF) << 8)  |
           (argb.b & 0xFF)
}

swap_rb :: proc "c" (pixels: [^]u32, count: i32) {
    for i in 0 ..< count {
        p := pixels[i]
        pixels[i] = (p & 0xFF00FF00) |
                    ((p & 0x00FF0000) >> 16) |
                    ((p & 0x000000FF) << 16)
    }
}

buffer_release :: proc "c" (data: rawptr, buffer:^wl.buffer) {
    libc.printf("Destory buffer")
    wl.buffer_destroy(buffer)
}
render_frame :: proc "c" (state: ^State) {
    state.stride = state.width * 4
    size         := state.stride * state.height

    fd := allocate_shm_file(cast(posix.off_t)size)
    defer posix.close(fd)

    pixels := posix.mmap(nil, cast(c.size_t)size,
        {.READ, .WRITE}, {.SHARED}, fd, 0)
    assert_contextless(pixels != nil && pixels != posix.MAP_FAILED,
        "Pixels cannot be nil or MAP_FAILED")
    pool := wl.shm_create_pool(state.shm, cast(i32)fd, cast(i32)size)
    buffer := wl.shm_pool_create_buffer(pool, 0,
        state.width, state.height,
        state.stride, wl.shm_format.argb8888)
    wl.buffer_add_listener(buffer,&state.buffer_listener,state)
    defer wl.shm_pool_destroy(pool)

    dpixels := cast([^]u32)pixels
    assert_contextless(dpixels != nil, "dpixels cannot be nil")
    canvas := olivec.canvas(dpixels,
        cast(uint)state.width,
        cast(uint)state.height,
        cast(uint)state.width)

    if !state.dpremultiply_alpha {
        olivec.fill(canvas, argb_to_hex(state.alpha_layer_color))
    }
    posix.munmap(pixels, cast(c.size_t)size)
    wl.surface_attach(state.surface, buffer, 0, 0)
    wl.surface_damage_buffer(state.surface, 0, 0, state.width, state.height)
    wl.surface_commit(state.surface)
}

layer_surface_configure :: proc "c" (
    data: rawptr,
    surface: ^xdg.layer_surface_v1,
    serial: u32,
    width: u32,
    height: u32,
) {
    state := cast(^State)data
    state.width = cast(i32)width
    state.height = cast(i32)height
    xdg.layer_surface_v1_ack_configure(surface, serial)
    if width > 0 && height > 0 {
       render_frame(state)
    }
}

setup_layer_shell :: proc "c" (state: ^State) {
    state.surface = wl.compositor_create_surface(state.compositor)
    assert_contextless(state.surface != nil, "Surface cannot be nil")

     for unsupported in state.unsupported {
         if unsupported != "alpha_modifier" {
             state.dpremultiply_alpha = true
             state.alpha_surface = wp.alpha_modifier_v1_get_surface(
                 state.alpha_modifier, state.surface)
             wp.alpha_modifier_surface_v1_set_multiplier(
                 state.alpha_surface,
                 cast(u32)(cast(f32)state.opacity * cast(f32)libc.UINT32_MAX))
         }
     }

     if !state.dpremultiply_alpha {
        state.alpha_layer_color = premultiply_hex_with_alpha(
                cast(u32)state.plain_layer_color, state.opacity)
     }
    state.layer_surface = xdg.layer_shell_v1_get_layer_surface(
        state.layer_shell,
        state.surface,
        nil,
        xdg.layer_shell_v1_layer.top,
        "gemway-top",
    )
    assert_contextless(state.layer_surface != nil, "LayerSurface cannot be nil")

    xdg.layer_surface_v1_add_listener(state.layer_surface,
        &state.layer_listener, state)
    xdg.layer_surface_v1_set_anchor(state.layer_surface,
        .top | .bottom | .left | .right)
    wl.surface_commit(state.surface)
}
