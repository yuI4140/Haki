extern fn void* wayland_window_create(char* title);
extern fn int wayland_window_run(void* handle);
extern fn void wayland_window_destroy(void* handle);
struct App {
    wl_display*    display;
    wl_registry*   registry;
    wl_compositor* compositor;
    wl_surface*    surface;
    xdg_wm_base*   wm_base;
    xdg_surface*   xdg_surface;
    xdg_toplevel*  toplevel;
    int closed;
    int failed;
};

fn void main()
{
    App* window =(App*) wayland_window_create("Hello from C3");
    if (window == null) return;
    wayland_window_run(window);
    wayland_window_destroy(window);
}

