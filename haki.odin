package main
import wl "vendor/wayland"
import "base:runtime"
import    "core:fmt"
import    "gstate"
import    "gstate/colors"
main :: proc(){
    // init
    state:=gstate.State{};
    state.premultiply_alpha=true
    state.ctx=runtime.default_context()
    state.opacity=0.2;
    state.plain_layer_color=colors.Colors.WHITE;
    fmt.printfln("StateSize: %d Bytes",size_of(gstate.State))
    setup_listeners(&state,global_listeners);
    setup_display(&state)
    setup_layer_shell(&state)
    for wl.display_dispatch(state.display)!=-1 {
    }
}
setup_display :: proc (state:^gstate.State) {
    state.display = wl.display_connect(nil)

    assert(state.display != nil, 
        "Display cannot be nil")

    state.registry = wl.display_get_registry(state.display)

    assert(state.registry != nil,
        "Registry cannot be nil")

    wl.registry_add_listener(
        state.registry, 
        &state.registry_listener,
        state)
    wl.display_roundtrip(state.display)

    assert(state.compositor != nil, 
        "Compositor cannot be nil")

    assert(state.layer_shell != nil,
        "Layer shell is not suppported")

    if (state.alpha_modifier == nil){
        fmt.printfln("alpha_modifier is not supported") 
        state.unsupported+={.AlphaModifier}
    }
    assert(state.seat != nil,
        "Seat is not suppported")
    wl.seat_add_listener(
        state.seat,
        &state.seat_listener,
        state)
}
