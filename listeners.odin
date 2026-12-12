package main
import wl "vendor/wayland"
import xdg "vendor/wayland/xdg"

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
PointerHandleEnter :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, surface: ^wl.surface,
    surface_x: i32, surface_y: i32,
)
PointerHandleLeave :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, surface: ^wl.surface,
)
PointerHandleMotion :: proc "c" (
    data: rawptr, pointer: ^wl.pointer, time: u32,
    surface_x: i32, surface_y: i32,
)
PointerHandleButton :: proc "c" (
    data: rawptr, pointer: ^wl.pointer,
    serial: u32, time: u32, button: u32,
    state: wl.pointer_button_state,
)
SeatCapabilities :: proc "c" (
    data: rawptr, seat_: ^wl.seat,
    capabilities_: wl.seat_capability
)
SeatName         ::  proc "c" (
    data: rawptr, seat: ^wl.seat,
    name: cstring
)
PointerHandle :: struct {
    enter: PointerHandleEnter,
    leave: PointerHandleLeave,
    motion: PointerHandleMotion,
    button: PointerHandleButton,
}
Listeners :: struct {
    registry_global        : RegistryGlobal,
    layer_surface_configure: LayerSurfaceConfigure,
    pointer_handle         : PointerHandle,
    buffer_release         : BufferRelease,
    seat_capabilities      : SeatCapabilities,
    seat_name              : SeatName,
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
        capabilities = listeners.seat_capabilities, 
        name = listeners.seat_name,
    }
    state.pointer_listener = wl.pointer_listener {
        enter  = listeners.pointer_handle.enter,
        leave  = listeners.pointer_handle.leave,
        motion = listeners.pointer_handle.motion,
        button = listeners.pointer_handle.button,
        axis   = nil,
    };
}
