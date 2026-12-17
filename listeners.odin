package main
import wl "vendor/wayland"
import    "vendor/wayland/xdg"
import    "seat"
import    "seat/pointer"
import    "seat/keyword"
import    "gstate"

// General
noop :: proc "c" (){}
BufferRelease :: proc "c" (
    data: rawptr, buffer: ^wl.buffer,
)
RegistryGlobal :: proc "c" (
    data: rawptr, registry: ^wl.registry,
    name: u32, interface: cstring, version: u32,
)
LayerSurfaceConfigure :: proc "c" (
    data: rawptr, layer_surface: ^xdg.layer_surface_v1,
    serial: u32, width: u32, height: u32,
)
// Seat
SeatCapabilities :: proc "c" (
    data: rawptr, seat_: ^wl.seat,
    capabilities_: wl.seat_capability
)
SeatName         ::  proc "c" (
    data: rawptr, seat: ^wl.seat,
    name: cstring
)
// SeatKeyword
SeatKeywordKey       :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, time: u32,
    key: u32, 
    state: wl.keyboard_key_state
)
SeatKeywordModifiers :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, mods_depressed: u32,
    mods_latched: u32, mods_locked: u32, 
    group: u32
)
SeatKeywordKeymap :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    format: wl.keyboard_keymap_format, fd: i32, size: u32,
)
SeatKeywordEnter :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, surface: ^wl.surface, 
    keys: wl.array
)
SeatKeywordLeave :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    serial: u32, surface: ^wl.surface,
)
SeatKeywordRepeatInfo :: proc "c" (
    data: rawptr, keyboard: ^wl.keyboard,
    rate: i32, delay: i32,
)
// SeatPointer
SeatPointerEnter :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, surface: ^wl.surface,
    surface_x: i32, surface_y: i32,
)
SeatPointerLeave :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, surface: ^wl.surface,
)
SeatPointerMotion :: proc "c" (
    data: rawptr, pointer: ^wl.pointer, time: u32,
    surface_x: i32, surface_y: i32,
)
SeatPointerButton :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, time: u32, button: u32,
    state: wl.pointer_button_state,
)
SeatPointerFrame :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
)
SeatPointerAxisSource :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    axis_source: wl.pointer_axis_source
)
SeatPointerAxis  ::  proc "c" (
    data: rawptr, pointer: ^wl.pointer, 
    time_: u32, axis_: wl.pointer_axis,
    value_: wl.fixed_t
)
SeatPointerAxisValue120 ::proc "c" (
    data: rawptr, pointer_: ^wl.pointer, 
    axis: wl.pointer_axis, value120_: i32
)

SeatKeyword :: struct {
    key        : SeatKeywordKey,
    modifiers  : SeatKeywordModifiers,
    keymap     : SeatKeywordKeymap,
    enter      : SeatKeywordEnter,
    leave      : SeatKeywordLeave,
    repeat_info: SeatKeywordRepeatInfo,
}

SeatPointer :: struct {
    enter         : SeatPointerEnter,
    leave         : SeatPointerLeave,
    motion        : SeatPointerMotion,
    button        : SeatPointerButton,
    frame         : SeatPointerFrame,
    axis          : SeatPointerAxis,
    axis_source   : SeatPointerAxisSource,
    axis_value120 : SeatPointerAxisValue120,
}
Seat :: struct {
    pointer         : SeatPointer,
    keyword         : SeatKeyword,
    capabilities    : SeatCapabilities,
    name            : SeatName,
}
Listeners :: struct {
    registry_global        : RegistryGlobal,
    layer_surface_configure: LayerSurfaceConfigure,
    seat                   : Seat,
    buffer_release         : BufferRelease,
}
setup_listeners :: proc "c" (
    state:^gstate.State, listeners:Listeners){
    state.registry_listener = wl.registry_listener{
        global        = listeners.registry_global,
        global_remove = nil,
    }
    state.layer_listener = xdg.layer_surface_v1_listener{
        configure    = listeners.layer_surface_configure, 
        closed       = nil,
    }
    state.buffer_listener = wl.buffer_listener {
        release= listeners.buffer_release,
    }
    state.seat_listener = wl.seat_listener {
        capabilities = listeners.seat.capabilities, 
        name         = listeners.seat.name,
    }
    state.pointer_listener = wl.pointer_listener {
        enter         = listeners.seat.pointer.enter,
        leave         = listeners.seat.pointer.leave,
        motion        = listeners.seat.pointer.motion,
        button        = listeners.seat.pointer.button,
        frame         = listeners.seat.pointer.frame, 
        axis_source   = listeners.seat.pointer.axis_source,
        axis_value120 = listeners.seat.pointer.axis_value120,
        axis          = listeners.seat.pointer.axis,
    };
    state.keyword_listener = wl.keyboard_listener {
        key         = listeners.seat.keyword.key,
        modifiers   = listeners.seat.keyword.modifiers,
        keymap      = listeners.seat.keyword.keymap,
        enter       = listeners.seat.keyword.enter,
        leave       = listeners.seat.keyword.leave,
        repeat_info = listeners.seat.keyword.repeat_info,
    }
}

global_listeners:Listeners=(Listeners) {
    registry_global         = gstate.registry_global,
    layer_surface_configure = layer_surface_configure,
    buffer_release          = buffer_release,
    seat                    = Seat {
        name         = seat.name,
        capabilities = seat.capabilities,
        pointer      = SeatPointer {
            motion        = pointer.motion,
            enter         = pointer.enter,
            frame         = pointer.frame,
            button        = pointer.button,
            axis_source   = pointer.axis_source,
            axis_value120 = pointer.axis_value120,
            leave         = cast(SeatPointerLeave )noop,
        },
        keyword      = SeatKeyword {
            key         = keyword.key,
            modifiers   = keyword.modifiers,
            keymap      = keyword.keymap,
            repeat_info = keyword.repeat_info,
            enter       = cast(SeatKeywordEnter)noop,
            leave       = cast(SeatKeywordLeave)noop,
        }
    },
}
