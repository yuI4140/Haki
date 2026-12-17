package seat
import wl "../vendor/wayland"
import    "core:fmt"
import    "../gstate"

name         :: proc "c" (
    data: rawptr, seat: ^wl.seat,
    name: cstring)
{
    state,ctx:=gstate.get_state_ctx(data)
    context=ctx
    fmt.printfln("SeatName: %s",name)
}
capabilities :: proc "c" (
    data: rawptr, seat: ^wl.seat,
    capabilities: wl.seat_capability
){
    state,ctx:=gstate.get_state_ctx(data)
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
        wl.pointer_add_listener(
        state.pointer,
        &state.pointer_listener,
        state)
        wl.keyboard_add_listener(
        state.keyword,
        &state.keyword_listener,
        state) 
    }else{
        wl.pointer_release(state.pointer)
        state.pointer=nil
        wl.keyboard_release(state.keyword)
        state.keyword=nil
    }
}
