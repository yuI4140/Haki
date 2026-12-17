package keyword

import wl "../../vendor/wayland"
import    "../../gstate"

key :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, time: u32,
    key: u32, 
    state: wl.keyboard_key_state
){
    state,ctx:=gstate.get_state_ctx(data)
    context=ctx
}
modifiers :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, mods_depressed: u32,
    mods_latched: u32, mods_locked: u32, 
    group: u32
){
    state,ctx:=gstate.get_state_ctx(data)
    context=ctx
}
keymap:: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    format: wl.keyboard_keymap_format, fd: i32, size: u32,
){}
repeat_info :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    rate: i32, delay: i32,
){}
