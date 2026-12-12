package main
import wl "vendor/wayland"
import    "vendor/wayland/xdg"
Noop :: proc "c" ()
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
SeatCapabilities :: proc "c" (
    data: rawptr, seat_: ^wl.seat,
    capabilities_: wl.seat_capability
)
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
SeatName         ::  proc "c" (
    data: rawptr, seat: ^wl.seat,
    name: cstring
)

SeatKeyword :: struct {
    key       : SeatKeywordKey,
    modifiers : SeatKeywordModifiers,
}
SeatPointer :: struct {
    enter : SeatPointerEnter,
    leave : SeatPointerLeave,
    motion: SeatPointerMotion,
    button: SeatPointerButton,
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
    state:^State, listeners:Listeners){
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
        enter  = listeners.seat.pointer.enter,
        leave  = listeners.seat.pointer.leave,
        motion = listeners.seat.pointer.motion,
        button = listeners.seat.pointer.button,
        axis   = nil,
    };
    state.keyword_listener = wl.keyboard_listener {
        key         = listeners.seat.keyword.key,
        modifiers   = listeners.seat.keyword.modifiers,
        keymap      = nil,
        enter       = nil,
        leave       = nil,
        repeat_info = nil,
    }
}

global_listeners:Listeners=(Listeners) {
    registry_global         = registry_global,
    layer_surface_configure = layer_surface_configure,
    buffer_release          = buffer_release,
    seat                    = Seat {
        name         = seat_name,
        capabilities = seat_capabilities,
        pointer      = SeatPointer {
            motion = pointer_motion,
            enter  = cast(SeatPointerEnter )noop,
            leave  = cast(SeatPointerLeave )noop,
            button = cast(SeatPointerButton)noop,
        },
        keyword      = SeatKeyword {
            key       = keyword_key,
            modifiers = keyword_modifiers,
        }
    },
}
