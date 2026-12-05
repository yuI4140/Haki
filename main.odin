package main
import wl "vendor/wayland"
import    "core:sys/posix"
import    "core:c"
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
    height:u32,
    width:u32,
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
                &xdg.layer_shell_v1_interface,
                1))
        }
        case wl.shm_interface.name:{
            state.shm=cast(^wl.shm)(
                setstate_of(binder,
                &wl.shm_interface,
                1))
        }
    }
}
render_frame :: proc (state:^State) {
    // 4 bytes per pixel (ARGB8888)
    stride:u32 = state.width * 4;
    size:u32   = stride * state.height;
    // 1. Create shared memory and wl_buffer (usually wrapped in a helper)
    fd:=allocate_shm_file(cast(posix.off_t)size);
    defer posix.close(fd)
    pixels:=posix.mmap(nil,cast(c.size_t)size,
        {.READ,.WRITE},.SHARED, fd, 0);
    //uint32_t *pixels = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    //struct wl_shm_pool *pool = wl_shm_create_pool(state->wl_shm, fd, size);
    //struct wl_buffer *buffer = wl_shm_pool_create_buffer(pool, 0,
    //    state->width, state->height, stride, WL_SHM_FORMAT_ARGB8888);
    //wl_shm_pool_destroy(pool);
    //close(fd);

    //// 2. Fill pixels with solid red (0xAARRGGBB)
    //for (int i = 0; i < state->width * state->height; ++i) {
    //    pixels[i] = 0xFFFF0000; 
    //}
    //munmap(pixels, size);

    //// 3. Attach buffer and commit to display it on screen
    //wl_surface_attach(state->wl_surface, buffer, 0, 0);
    //wl_surface_damage_buffer(state->wl_surface, 0, 0, state->width, state->height);
    //wl_surface_commit(state->wl_surface);
}
layer_surface_configure :: proc "c" ( data:rawptr,
        surface:^xdg.layer_surface_v1,
        serial:u32,width:u32,height:u32) {
    state:=cast(^State)data
    // 1. Update internal dimensions
    state.width = width
    state.height= height
    // 2. Acknowledge the specific configure event using its serial
    xdg.layer_surface_v1_ack_configure(surface,serial);
    // 3. Resize/render buffers and call wl_surface_commit(state->wl_surface)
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

    // init normal compositor surface
    state.surface = wl.compositor_create_surface(state.compositor)
    assert(state.surface != nil, "Surface cannot be nil")

    // init layer_surfac
    state.layer_surface=xdg.layer_shell_v1_get_layer_surface(
        state.layer_shell,
        state.surface,
        nil,
        xdg.layer_shell_v1_layer.top,
        "gemway-top"
    );
    assert(state.layer_surface!=nil,"LayerSurface cannot be nil")

}

main :: proc(){
    state:=State{}
    init_state(&state,registry_global);
    for wl.display_dispatch(state.display)!=-1 {}
}
