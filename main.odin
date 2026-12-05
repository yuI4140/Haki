package main
import wl "vendor/wayland"
import xdg"vendor/wayland/xdg"
State :: struct {
    display          :^wl.display,
    registry         :^wl.registry,
    registry_listener:wl.registry_listener,
    compositor       :^wl.compositor, 
    surface          :^wl.surface,
    buffer           :^wl.buffer,
    shm              :^wl.shm,
    layer_shell      :^xdg.layer_shell_v1,
    layer_surface    :^xdg.layer_surface_v1,
    layer_listener: xdg.layer_surface_v1_listener,
    height:i32,
    width:i32,
}
main :: proc(){
    state:State=State{}
    listeners:Listeners=(Listeners){
        registry_global=registry_global,
        layer_surface_configure=layer_surface_configure,
    }
    setup_listeners(&state,listeners);
    setup_display(&state)
    setup_layer_shell(&state)
    for wl.display_dispatch(state.display)!=-1 {
    }
}
