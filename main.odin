package main
import wl "vendor/wayland"
import    "core:fmt"
import    "core:mem"
import    "vendor/wayland/xdg"
import    "vendor/wayland/wp"
// TODO list: 
// - add support for multiple monitors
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
    dpremultiply_alpha:  bool,
    opacity           :  f32,
    plain_layer_color :  Colors,
    alpha_layer_color :  [4]u32,
    // know if a ext is supported
    unsupported       :  [dynamic]cstring,
    //allocator         :   mem.Allocator,
}
main :: proc(){
    state:State=State{}
    // init
    state.opacity=0.2;
    state.plain_layer_color=Colors.WHITE;
    fmt.printfln("StateSize: %d",size_of(State))
    // add funcs to listeners
    listeners:Listeners=(Listeners){
        registry_global=registry_global,
        layer_surface_configure=layer_surface_configure,
        buffer_release=buffer_release,
        pointer_handle=PointerHandle{
            motion=mouse_motion,
        },
        seat_capabilities = seat_capabilities,
        seat_name         = seat_name,
    }
    setup_listeners(&state,listeners);
    setup_display(&state)
    setup_layer_shell(&state)
    for wl.display_dispatch(state.display)!=-1 {
    }
}
