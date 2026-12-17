package colors

import "core:math"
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
