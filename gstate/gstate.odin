package gstate
import wl "../vendor/wayland"
import    "../vendor/wayland/xdg"
import    "../vendor/wayland/wp"
import    "colors"
import    "base:runtime"

// TODO list: 
// - add support for multiple monitors
Unsupported :: bit_set[ enum {
    AlphaModifier,
}]
State :: struct {
    display           : ^wl.display,
    registry          : ^wl.registry,
    registry_listener : wl.registry_listener,
    compositor        : ^wl.compositor,
    surface           : ^wl.surface,
    buffer            : ^wl.buffer,
    buffer_listener   : wl.buffer_listener,
    shm               : ^wl.shm,
    output            : ^wl.output,
    seat              : ^wl.seat,
    seat_listener     : wl.seat_listener,
    // seats structs
    keyword           : ^wl.keyboard,
    keyword_listener  : wl.keyboard_listener,
    pointer           : ^wl.pointer,
    pointer_listener  : wl.pointer_listener,
    // extensions
    layer_shell       : ^xdg.layer_shell_v1,
    layer_surface     : ^xdg.layer_surface_v1,
    layer_listener    : xdg.layer_surface_v1_listener,
    cursor_manger     : ^wp.cursor_shape_manager_v1,
    cursor_device     : ^wp.cursor_shape_device_v1,
    alpha_modifier    : ^wp.alpha_modifier_v1,
    alpha_surface     : ^wp.alpha_modifier_surface_v1,
    // other variables
    last_enter_serial :  u32,
    height            :  i32,
    width             :  i32,
    stride            :  i32,
    premultiply_alpha:  bool,
    opacity           :  f32,
    plain_layer_color :  colors.Colors,
    alpha_layer_color :  [4]u32,
    // know if a ext is supported
    unsupported       :  Unsupported,
    //allocator       :   mem.Allocator,
    ctx               : runtime.Context,
}
get_state_ctx :: proc "c" (data:rawptr) -> (^State,runtime.Context) {
    state:=cast(^State)data;
    return state,state.ctx
}
get_ctx :: proc() -> runtime.Context {
    return runtime.default_context()
}
