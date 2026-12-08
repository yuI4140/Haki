package olivec

AA_RES :: 2
DEFAULT_FONT_HEIGHT :: 6
DEFAULT_FONT_WIDTH :: 6

Font :: struct {
    width: uint,
    height: uint,
    glyphs: cstring,
}
Canvas :: struct {
    pixels: [^]u32,
    width: uint,
    height: uint,
    stride: uint,
}
Normalized_Rect :: struct {
    x1: i32,
    x2: i32,
    y1: i32,
    y2: i32,
    ox1: i32,
    ox2: i32,
    oy1: i32,
    oy2: i32,
}

@(default_calling_convention = "c")
foreign olivec_runic {
    @(link_name = "olivec_canvas")
    canvas :: proc(pixels: [^]u32, width: uint, height: uint, stride: uint) -> Canvas ---

    @(link_name = "olivec_subcanvas")
    subcanvas :: proc(oc: Canvas, x: i32, y: i32, w: i32, h: i32) -> Canvas ---

    @(link_name = "olivec_in_bounds")
    in_bounds :: proc(oc: Canvas, x: i32, y: i32) -> b8 ---

    @(link_name = "olivec_blend_color")
    blend_color :: proc(c1: ^u32, c2: u32) ---

    @(link_name = "olivec_fill")
    fill :: proc(oc: Canvas, color: u32) ---

    @(link_name = "olivec_rect")
    rect :: proc(oc: Canvas, x: i32, y: i32, w: i32, h: i32, color: u32) ---

    @(link_name = "olivec_frame")
    frame :: proc(oc: Canvas, x: i32, y: i32, w: i32, h: i32, thiccness: uint, color: u32) ---

    @(link_name = "olivec_circle")
    circle :: proc(oc: Canvas, cx: i32, cy: i32, r: i32, color: u32) ---

    @(link_name = "olivec_ellipse")
    ellipse :: proc(oc: Canvas, cx: i32, cy: i32, rx: i32, ry: i32, color: u32) ---

    @(link_name = "olivec_line")
    line :: proc(oc: Canvas, x1: i32, y1: i32, x2: i32, y2: i32, color: u32) ---

    @(link_name = "olivec_normalize_triangle")
    normalize_triangle :: proc(width: uint, height: uint, x1: i32, y1: i32, x2: i32, y2: i32, x3: i32, y3: i32, lx: ^i32, hx: ^i32, ly: ^i32, hy: ^i32) -> b8 ---

    @(link_name = "olivec_barycentric")
    barycentric :: proc(x1: i32, y1: i32, x2: i32, y2: i32, x3: i32, y3: i32, xp: i32, yp: i32, u1: ^i32, u2: ^i32, det: ^i32) -> b8 ---

    @(link_name = "olivec_triangle")
    triangle :: proc(oc: Canvas, x1: i32, y1: i32, x2: i32, y2: i32, x3: i32, y3: i32, color: u32) ---

    @(link_name = "olivec_triangle3c")
    triangle3c :: proc(oc: Canvas, x1: i32, y1: i32, x2: i32, y2: i32, x3: i32, y3: i32, c1: u32, c2: u32, c3: u32) ---

    @(link_name = "olivec_triangle3z")
    triangle3z :: proc(oc: Canvas, x1: i32, y1: i32, x2: i32, y2: i32, x3: i32, y3: i32, z1: f32, z2: f32, z3: f32) ---

    @(link_name = "olivec_triangle3uv")
    triangle3uv :: proc(oc: Canvas, x1: i32, y1: i32, x2: i32, y2: i32, x3: i32, y3: i32, tx1: f32, ty1: f32, tx2: f32, ty2: f32, tx3: f32, ty3: f32, z1: f32, z2: f32, z3: f32, texture: Canvas) ---

    @(link_name = "olivec_triangle3uv_bilinear")
    triangle3uv_bilinear :: proc(oc: Canvas, x1: i32, y1: i32, x2: i32, y2: i32, x3: i32, y3: i32, tx1: f32, ty1: f32, tx2: f32, ty2: f32, tx3: f32, ty3: f32, z1: f32, z2: f32, z3: f32, texture: Canvas) ---

    @(link_name = "olivec_text")
    text :: proc(oc: Canvas, text: cstring, x: i32, y: i32, font: Font, size: uint, color: u32) ---

    @(link_name = "olivec_sprite_blend")
    sprite_blend :: proc(oc: Canvas, x: i32, y: i32, w: i32, h: i32, sprite: Canvas) ---

    @(link_name = "olivec_sprite_copy")
    sprite_copy :: proc(oc: Canvas, x: i32, y: i32, w: i32, h: i32, sprite: Canvas) ---

    @(link_name = "olivec_sprite_copy_bilinear")
    sprite_copy_bilinear :: proc(oc: Canvas, x: i32, y: i32, w: i32, h: i32, sprite: Canvas) ---

    @(link_name = "olivec_pixel_bilinear")
    pixel_bilinear :: proc(sprite: Canvas, nx: i32, ny: i32, w: i32, h: i32) -> u32 ---

    @(link_name = "olivec_normalize_rect")
    normalize_rect :: proc(x: i32, y: i32, w: i32, h: i32, canvas_width: uint, canvas_height: uint, nr: ^Normalized_Rect) -> b8 ---

}

when (ODIN_OS == .Windows) {

foreign import olivec_runic "system:olivec.lib"

} else {

when ODIN_OS == .Linux {
    foreign import olivec_runic "libolivec.a"
}
}
