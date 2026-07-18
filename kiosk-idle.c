/*
 * SPDX-License-Identifier: MIT
 *
 * Make Weston's kiosk-shell power down outputs when the compositor becomes
 * idle. Input wake-up is handled by libweston's normal compositor wake path.
 */

#include <stdlib.h>

#include <libweston/libweston.h>

struct kiosk_idle {
	struct weston_compositor *compositor;
	struct wl_listener idle_listener;
	struct wl_listener destroy_listener;
};

static void
handle_idle(struct wl_listener *listener, void *data)
{
	struct kiosk_idle *idle =
		wl_container_of(listener, idle, idle_listener);

	(void)data;
	weston_log("weston-kiosk-idle: powering outputs off\n");
	weston_compositor_sleep(idle->compositor);
}

static void
handle_destroy(struct wl_listener *listener, void *data)
{
	struct kiosk_idle *idle =
		wl_container_of(listener, idle, destroy_listener);

	(void)data;
	wl_list_remove(&idle->idle_listener.link);
	wl_list_remove(&idle->destroy_listener.link);
	free(idle);
}

WL_EXPORT int
wet_module_init(struct weston_compositor *compositor, int *argc, char *argv[])
{
	struct kiosk_idle *idle;

	(void)argc;
	(void)argv;

	idle = calloc(1, sizeof(*idle));
	if (!idle)
		return -1;

	idle->compositor = compositor;
	idle->idle_listener.notify = handle_idle;
	wl_signal_add(&compositor->idle_signal, &idle->idle_listener);

	idle->destroy_listener.notify = handle_destroy;
	wl_signal_add(&compositor->destroy_signal, &idle->destroy_listener);

	weston_log("weston-kiosk-idle: module loaded\n");
	return 0;
}
