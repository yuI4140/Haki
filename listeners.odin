package main
import wl "vendor/wayland"
import xdg "vendor/wayland/xdg"
RegistryGlobal :: proc "c" (rawptr, ^wl.registry,
        u32, cstring, u32)
LayerSurfaceConfigure ::  proc "c"(
    rawptr,^xdg.layer_surface_v1,u32,u32,u32)
Listeners :: struct {
    registry_global        :RegistryGlobal,
    layer_surface_configure:LayerSurfaceConfigure,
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
}
