package pointer

import wl "../../vendor/wayland"
import    "../../gstate"

motion :: proc "c" (
    data: rawptr, pointer: ^wl.pointer, time: u32,
    surface_x: i32, surface_y: i32,
){
    state,ctx:=gstate.get_state_ctx(data)
    context=ctx
    //libc.printf("pointer mouse")
}
frame :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
){
}
button :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, time: u32, button: u32,
    state: wl.pointer_button_state,
){
}
// unused functions (for now)
enter :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, surface: ^wl.surface,
    surface_x: i32, surface_y: i32,
){}
axis_source :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    axis_source: wl.pointer_axis_source
){}
axis_value120 ::proc "c" (
    data: rawptr, pointer_: ^wl.pointer, 
    axis: wl.pointer_axis, value120_: i32
){}
