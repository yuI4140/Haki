package main
import wl "vendor/wayland"
import    "core:sys/posix"
import    "core:c"
import xdg"vendor/wayland/xdg"
render_frame :: proc  "c" (state:^State) {
    // 4 bytes per pixel (ARGB8888)
    stride:= state.width * 4;
    size  := stride * state.height;
    // Create fd
    fd:=allocate_shm_file(cast(posix.off_t)size);
    defer posix.close(fd)
    // allocate pixels
    pixels:=posix.mmap(nil,cast(c.size_t)size,
        {.READ,.WRITE},{.SHARED}, fd, 0);
    assert_contextless(pixels!=nil || 
        pixels == posix.MAP_FAILED,
        "Pixels cannot be nil or MAP_FAILED")
    // create shm pool
    pool := wl.shm_create_pool(state.shm,
              cast(i32)fd,cast(i32)size);
    // create buffer
    buffer := wl.shm_pool_create_buffer(pool, 0,
        state.width,state.height,
        stride, wl.shm_format.argb8888);
    wl.shm_pool_destroy(pool);

    // fill with color #CF0041 with 0xFF as Alpha
    dpixels:=cast([^]u32)pixels;
    assert_contextless(dpixels!=nil,
        "dpixels cannot be nil")
    for i:i32= 0; i < state.width * state.height;i+=1 {
        dpixels[i] = 0x10CF0041
    }
    pixels=cast(rawptr)dpixels;
    posix.munmap(pixels,cast(c.size_t)size);
    //// Attach buffer 
    wl.surface_attach(state.surface,buffer,0,0);
    //// set damage to send an event to update screen
    wl.surface_damage(state.surface,
        0,0,state.width,state.height);
    // commit the event
    wl.surface_commit(state.surface);
}
layer_surface_configure :: proc "c" ( data:rawptr,
        surface:^xdg.layer_surface_v1,
        serial:u32,width:u32,height:u32) {
    state:=cast(^State)data
    state.width = cast(i32)width
    state.height= cast(i32)height
    xdg.layer_surface_v1_ack_configure(surface,serial);
     if width > 0 && height > 0 {
        render_frame(state)
    }
}
setup_layer_shell :: proc "c"(state:^State){
    state.surface = wl.compositor_create_surface(
        state.compositor)

    assert_contextless(state.surface != nil,
        "Surface cannot be nil")
    // init layer_surface
    state.layer_surface=xdg.layer_shell_v1_get_layer_surface(
        state.layer_shell,
        state.surface,
        nil,
        xdg.layer_shell_v1_layer.top,
        "gemway-top"
    );
    assert_contextless(state.layer_surface!=nil,
        "LayerSurface cannot be nil")

    xdg.layer_surface_v1_add_listener(state.layer_surface,
        &state.layer_listener, state)
    // set_anchor for width:auto
    xdg.layer_surface_v1_set_anchor(state.layer_surface,
     .top | .bottom | .left | .right)
    wl.surface_commit(state.surface)

}
