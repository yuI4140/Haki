package main
import wl "vendor/wayland"
import    "core:fmt"
import    "core:mem"
import    "vendor/wayland/xdg"
import    "vendor/wayland/wp"
State :: struct {
    display           : ^wl.display,
    registry          : ^wl.registry,
    registry_listener : wl.registry_listener,
    compositor        : ^wl.compositor,
    surface           : ^wl.surface,
    buffer            : ^wl.buffer,
    shm               : ^wl.shm,
    seat              : ^wl.seat,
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
    // know if a ext is supported
    unsupported       :  [dynamic]cstring,
    //allocator         :   mem.Allocator,
}
main :: proc(){
    state:State=State{}
    fmt.printfln("StateSize: %d",size_of(State))
    listeners:Listeners=(Listeners){
        registry_global=registry_global,
        layer_surface_configure=layer_surface_configure,
    }
    setup_listeners(&state,listeners);
    setup_display(&state)
    setup_layer_shell(&state)
    for wl.display_dispatch(state.display)!=-1 {
    }
}
