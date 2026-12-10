package main
import wl "vendor/wayland"
import    "core:c/libc"
seat_capabilities :: proc "c" (
    data: rawptr, seat: ^wl.seat,
    capabilities: wl.seat_capability
){
    state := cast(^State)data
    state.pointer = wl.seat_get_pointer(seat)
    wl.pointer_add_listener(state.pointer, &state.pointer_listener, state)
}
mouse_motion :: proc "c" (
    data: rawptr, pointer: ^wl.pointer, time: u32,
    surface_x: i32, surface_y: i32,
){
    libc.printf("Mouse: X: %d, Y:%d",surface_x,surface_y)
}
