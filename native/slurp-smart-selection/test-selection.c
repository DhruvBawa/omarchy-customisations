// Exercise the patched static callbacks without opening a Wayland display.
#define main slurp_main
#include "main.c"
#undef main
#include <assert.h>

static void button(struct slurp_seat *seat, unsigned code, unsigned action) {
    pointer_handle_button(seat, NULL, 0, 0, code, action);
}

int main(void) {
    struct slurp_state state = {.running = true};
    struct slurp_seat seat = {.state = &state};
    struct slurp_selection *pointer = &seat.pointer_selection;
    struct slurp_box monitor = {.width = 800, .height = 600};
    struct slurp_box window = {.width = 200, .height = 100};
    wl_list_init(&state.outputs);
    wl_list_init(&state.boxes);
    wl_list_insert(&state.boxes, &monitor.link);
    wl_list_insert(&state.boxes, &window.link);
    pointer->x = pointer->y = 10;
    seat_update_selection(&seat);
    button(&seat, BTN_LEFT, WL_POINTER_BUTTON_STATE_RELEASED);
    assert(state.running);
    button(&seat, BTN_LEFT, WL_POINTER_BUTTON_STATE_PRESSED);
    button(&seat, BTN_LEFT, WL_POINTER_BUTTON_STATE_RELEASED);
    assert(state.running);

    // Coordinates are inclusive. Reject 4x5 and 5x4, accept 5x5.
    for (int i = 0; i < 3; i++) {
        button(&seat, BTN_LEFT, WL_POINTER_BUTTON_STATE_PRESSED);
        pointer->x += i == 0 ? 3 : 4;
        pointer->y += i == 1 ? 3 : 4;
        handle_active_selection_motion(&seat, pointer);
        button(&seat, BTN_LEFT, WL_POINTER_BUTTON_STATE_RELEASED);
        assert(state.running == (i < 2));
    }
    assert(state.result.width == 5 && state.result.height == 5);
    state.running = true;
    button(&seat, BTN_RIGHT, WL_POINTER_BUTTON_STATE_PRESSED);
    assert(!state.running && state.result.width == 200);
    state.running = true;
    pointer->x = 400;
    button(&seat, BTN_RIGHT, WL_POINTER_BUTTON_STATE_PRESSED);
    assert(!state.running && state.result.width == 800);
    puts("Selection tests passed");
}
