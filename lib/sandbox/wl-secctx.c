/* wl-secctx: register a Wayland security-context listener socket, then block.
 *
 * usage: wl-secctx <socket-path> <app-id>
 *
 * Creates a listening AF_UNIX socket at <socket-path> and hands it to the
 * compositor via wp_security_context_manager_v1. Clients that connect to that
 * socket are tagged with a security context, so wlroots/sway withhold the
 * privileged protocols (screencopy, virtual keyboard/pointer, data-control,
 * layer-shell, ...). The process then blocks holding the write end of a pipe;
 * when it is killed the compositor sees EOF on the close-fd and tears the
 * listener down. The launcher kills it once the sandboxed app has exited.
 */
#define _GNU_SOURCE
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <wayland-client.h>
#include "security-context-v1-client-protocol.h"

static struct wp_security_context_manager_v1 *mgr = NULL;

static void on_global(void *data, struct wl_registry *reg, uint32_t name,
                      const char *iface, uint32_t version) {
    (void)data; (void)version;
    if (strcmp(iface, wp_security_context_manager_v1_interface.name) == 0)
        mgr = wl_registry_bind(reg, name,
                               &wp_security_context_manager_v1_interface, 1);
}
static void on_global_remove(void *data, struct wl_registry *reg, uint32_t name) {
    (void)data; (void)reg; (void)name;
}
static const struct wl_registry_listener registry_listener = {
    .global = on_global,
    .global_remove = on_global_remove,
};

int main(int argc, char **argv) {
    if (argc < 3) {
        fprintf(stderr, "usage: %s <socket-path> <app-id>\n", argv[0]);
        return 2;
    }
    const char *sockpath = argv[1];
    const char *appid = argv[2];

    struct wl_display *dpy = wl_display_connect(NULL);
    if (!dpy) {
        perror("wl-secctx: wl_display_connect");
        return 1;
    }
    struct wl_registry *reg = wl_display_get_registry(dpy);
    wl_registry_add_listener(reg, &registry_listener, NULL);
    wl_display_roundtrip(dpy);
    if (!mgr) {
        fprintf(stderr, "wl-secctx: compositor has no security-context-v1\n");
        return 1;
    }

    int listen_fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
    if (listen_fd < 0) { perror("wl-secctx: socket"); return 1; }

    struct sockaddr_un addr = { .sun_family = AF_UNIX };
    if (strlen(sockpath) >= sizeof(addr.sun_path)) {
        fprintf(stderr, "wl-secctx: socket path too long\n");
        return 1;
    }
    strcpy(addr.sun_path, sockpath);
    unlink(sockpath);
    if (bind(listen_fd, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        perror("wl-secctx: bind");
        return 1;
    }
    if (listen(listen_fd, 128) < 0) { perror("wl-secctx: listen"); return 1; }

    /* close_fd (read end) goes to the compositor; it gets EOF when we, the only
     * holder of the write end, are killed. */
    int pipefd[2];
    if (pipe2(pipefd, O_CLOEXEC) < 0) { perror("wl-secctx: pipe2"); return 1; }
    int close_fd = pipefd[0];
    int keep_fd  = pipefd[1];

    struct wp_security_context_v1 *ctx =
        wp_security_context_manager_v1_create_listener(mgr, listen_fd, close_fd);
    wp_security_context_v1_set_sandbox_engine(ctx, "org.nixos.bwrap");
    wp_security_context_v1_set_app_id(ctx, appid);
    wp_security_context_v1_commit(ctx);
    wl_display_roundtrip(dpy);
    wp_security_context_v1_destroy(ctx);

    close(listen_fd);  /* the compositor dup'd it */
    close(close_fd);   /* the compositor dup'd its end */

    (void)keep_fd;     /* held open on purpose: closing it tears the context down */
    pause();           /* the launcher sends SIGTERM when the app has exited */
    return 0;
}
