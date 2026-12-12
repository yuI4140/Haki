package main
import wl "vendor/wayland"
import    "core:c/libc"
seat_name         :: proc "c" (
    data: rawptr, seat: ^wl.seat,
    name: cstring)
{
    libc.printf("SeatName: %s\n",name)
}
seat_capabilities :: proc "c" (
    data: rawptr, seat: ^wl.seat,
    capabilities: wl.seat_capability
){
    state:=cast(^State)data;
    libc.printf("capabilities: %d\n",capabilities);
}
mouse_motion :: proc "c" (
    data: rawptr, pointer: ^wl.pointer, time: u32,
    surface_x: i32, surface_y: i32,
){
    libc.printf("Mouse: X: %d, Y:%d",surface_x,surface_y)
}
