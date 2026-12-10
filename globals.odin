package main
import wl "vendor/wayland"
import    "core:c/libc"
import    "vendor/wayland/xdg"
import    "vendor/wayland/wp"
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
                &wl.compositor_interface, 6))
        } 
        case xdg.layer_shell_v1_interface.name:{
            state.layer_shell=cast(type_of(state.layer_shell))(
                setstate_of(binder,
                &xdg.layer_shell_v1_interface, 5)
            )
        } 
        case wp.alpha_modifier_v1_interface.name:{
            state.alpha_modifier=cast(type_of(state.alpha_modifier))(
                setstate_of(binder,
                &wp.alpha_modifier_v1_interface, 1)
            )
        }
        case wl.output_interface.name: {
            state.output=cast(type_of(state.output))(
                setstate_of(binder,
                &wl.output_interface, 4)
            )
        }
        case wl.seat_interface.name: {
            state.seat=cast(type_of(state.seat))(
                setstate_of(binder,
                &wl.seat_interface, 9)
            )
        }
        case wl.shm_interface.name: {
                state.shm=cast(^wl.shm)(
                setstate_of(binder,
                &wl.shm_interface,
                2))
        }
    }
}
