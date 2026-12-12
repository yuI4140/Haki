package main
import wl "vendor/wayland"
import "core:c/libc"
setup_display :: proc (state:^State) {
    state.display = wl.display_connect(nil)

    assert_contextless(state.display != nil, 
        "Display cannot be nil")

    state.registry = wl.display_get_registry(state.display)

    assert_contextless(state.registry != nil,
        "Registry cannot be nil")

    wl.registry_add_listener(
        state.registry, 
        &state.registry_listener,
        state)
    wl.display_roundtrip(state.display)

    assert_contextless(state.compositor != nil, 
        "Compositor cannot be nil")

    assert_contextless(state.layer_shell != nil,
        "Layer shell is not suppported")
    if (state.alpha_modifier == nil){
        libc.printf("alpha_modifier is not supported\n") 
        append(&state.unsupported, "alpha_modifier")
    }
    assert_contextless(state.seat != nil,
        "Seat is not suppported")
    wl.seat_add_listener(
        state.seat,
        &state.seat_listener,
        state)
   wl.pointer_add_listener(
       state.pointer,
       &state.pointer_listener,
       state)
   //wl.keyboard_add_listener(
   //    state.keyword,
   //    &state.keyword_listener,
   //    state) 
}
