package main
import wl "vendor/wayland"
import    "core:fmt"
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
    state,ctx:=get_state_ctx(data)
    context=ctx
    has_pointer  := (u32(capabilities) & 
                     u32(wl.seat_capability.pointer))  != 0
    has_keyboard := (u32(capabilities) &
                    u32(wl.seat_capability.keyboard))!= 0 
    if has_pointer && has_keyboard {
        fmt.printfln("Got Mouse and keyboard")
        state.pointer = wl.seat_get_pointer(seat)
        assert(state.pointer!=nil,"Pointer cannot be nil")
        state.keyword = wl.seat_get_keyboard(seat)
        assert(state.keyword!=nil,"Keyword cannot be nil")
    }else{
        wl.pointer_release(state.pointer)
        state.pointer=nil
        wl.keyboard_release(state.keyword)
        state.keyword=nil
    }
}
pointer_motion :: proc "c" (
    data: rawptr, pointer: ^wl.pointer, time: u32,
    surface_x: i32, surface_y: i32,
){
    state,ctx:=get_state_ctx(data)
    context=ctx
    //libc.printf("pointer mouse")
}
keyword_key :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, time: u32,
    key: u32, 
    state: wl.keyboard_key_state
){
    state,ctx:=get_state_ctx(data)
    context=ctx
}
keyword_modifiers :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, mods_depressed: u32,
    mods_latched: u32, mods_locked: u32, 
    group: u32
){
    state,ctx:=get_state_ctx(data)
    context=ctx
}
