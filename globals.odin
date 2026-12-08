package main
import wl "vendor/wayland"
import xdg"vendor/wayland/xdg"
import wp "vendor/wayland/wp"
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
registry_global:: proc "c" (
    data:rawptr,registry:^wl.registry,
    name:u32,interface:cstring,version:u32) {
    state:=cast(^State)data;
    binder:=(Binder){
        registry=registry,
        name=name
    }
    switch(interface){
        case wl.compositor_interface.name:{
            state.compositor=cast(type_of(state.compositor))(
                setstate_of(binder,
                &wl.compositor_interface, 4))
        } 
        case xdg.layer_shell_v1_interface.name:{
            state.layer_shell=cast(type_of(state.layer_shell))(
                setstate_of(binder,
                &xdg.layer_shell_v1_interface, 1)
            )
        } 
        case wp.alpha_modifier_v1_interface.name:{
            state.alpha_modifier=cast(type_of(state.alpha_modifier))(
                setstate_of(binder,
                &wp.alpha_modifier_v1_interface, 1)
            )
        }
        case wp.cursor_shape_manager_v1_interface.name:{
            state.cursor_manger=cast(type_of(state.cursor_manger))(
                setstate_of(binder,
                &wp.cursor_shape_manager_v1_interface, 1)
            )
        }
        case wp.cursor_shape_device_v1_interface.name:{
            state.cursor_device=cast(type_of(state.cursor_device))(
                setstate_of(binder,
                &wp.cursor_shape_device_v1_interface, 1)
            )
        }
        case wl.shm_interface.name: {
                state.shm=cast(^wl.shm)(
                setstate_of(binder,
                &wl.shm_interface,
                1))
        }
    }
}
