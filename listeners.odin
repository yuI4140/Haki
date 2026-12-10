package main
import wl "vendor/wayland"
import xdg "vendor/wayland/xdg"
RegistryGlobal :: proc "c" (rawptr, ^wl.registry,
        u32, cstring, u32)
LayerSurfaceConfigure ::  proc "c"(
    rawptr,^xdg.layer_surface_v1,u32,u32,u32)
PointerHandleEnter    :: proc "c" (
    rawptr,^wl.pointer, u32, ^wl.surface, i32, i32
)
PointerHandleLeave    :: proc "c" (
    rawptr, ^wl.pointer, u32, ^wl.surface
)
PointerHandleMotion   :: proc "c" (
   rawptr, ^wl.pointer, u32, i32, i32
)
PointerHandleButton   :: proc "c" (
  rawptr, ^wl.pointer, u32, u32, u32,
  wl.pointer_button_state
)
PointerHandle :: struct {
    enter: PointerHandleEnter,
    leave: PointerHandleLeave,
    motion: PointerHandleMotion,
    button: PointerHandleButton,
}
Listeners :: struct {
    registry_global        :RegistryGlobal,
    layer_surface_configure:LayerSurfaceConfigure,
    pointer_handle         : PointerHandle,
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
    state.pointer_listener = wl.pointer_listener {
        enter  = listeners.pointer_handle.enter,
        leave  = listeners.pointer_handle.leave,
        motion = listeners.pointer_handle.motion,
        button = listeners.pointer_handle.button,
        axis   = nil,
    };
}
