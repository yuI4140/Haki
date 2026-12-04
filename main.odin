package main
//import "core:fmt"
//import "core:crypto/sha3"
//import "core:c/libc"
import wl "vendor/wayland"
import xdg "vendor/wayland/xdg"
//import xdg "vendor/wayland/xdg"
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
}
Binder :: struct {
    name: u32,
    registry:^wl.registry,
}
setstate_of :: proc "c" (binder:Binder,
    interface:^wl.interface,version:u32) -> rawptr {
    return wl.registry_bind(
        binder.registry, 
        binder.name,
        interface,
        version);
}
registry_global:: proc "c"(
    data:rawptr,registry:^wl.registry,
    name:u32,interface:cstring,version:u32) {
    state:=cast(^State)data;
    binder:=(Binder){
        registry=registry,
        name=name
    }
    switch(interface){
        case wl.compositor_interface.name:{
            state.compositor=cast(^wl.compositor)(
                setstate_of(binder,
                &wl.compositor_interface,
                4))
        } 
        case xdg.layer_shell_v1_interface.name:{
            state.layer_shell=cast(^xdg.layer_shell_v1)(
                setstate_of(binder,
                &wl.compositor_interface,
                1))
        }
        case wl.shm_interface.name:{
            state.shm=cast(^wl.shm)(
                setstate_of(binder,
                &wl.compositor_interface,
                1))
        }
    }
}
init_state :: proc(state: ^State, registry_global: proc "c" (rawptr, ^wl.registry, u32, cstring, u32)) {
    registry_global_del :: proc "c" (data: rawptr, registry: ^wl.registry, name: u32) {}

    state.registry_listener = wl.registry_listener{
        global        = registry_global,
        global_remove = registry_global_del,
    }

    state.display = wl.display_connect(nil)
    assert(state.display != nil, "Display cannot be nil")

    state.registry = wl.display_get_registry(state.display)
    assert(state.registry != nil, "Registry cannot be nil")

    wl.registry_add_listener(state.registry, &state.registry_listener, state)

    wl.display_roundtrip(state.display)

    assert(state.compositor != nil, "Compositor cannot be nil")
    assert(state.layer_shell != nil, "Layer shell cannot be nil")

    state.surface = wl.compositor_create_surface(state.compositor)
    assert(state.surface != nil, "Surface cannot be nil")
}

main :: proc(){
    state:=State{}
    init_state(&state,registry_global);
    state.layer_surface=xdg.layer_shell_v1_get_layer_surface(
        state.layer_shell,
        state.surface,
        nil,
        xdg.layer_shell_v1_layer.top,
        "gemway-top"
    );
    assert(state.layer_surface!=nil,"LayerSurface cannot be nil")
    for wl.display_dispatch(state.display)!=-1 {}
}
