CC ?= cc
PKG_CONFIG ?= pkg-config
PREFIX ?= /usr/local
LIBDIR ?= $(PREFIX)/lib
WESTON_MODULE_DIR ?= $(LIBDIR)/weston
DESTDIR ?=

LIBWESTON_PKG ?= $(shell $(PKG_CONFIG) --list-all 2>/dev/null | \
	sed -n 's/^\(libweston-[0-9][0-9]*\)[[:space:]].*/\1/p' | sort -V | tail -n 1)

ifeq ($(strip $(LIBWESTON_PKG)),)
$(error No versioned libweston pkg-config package was found)
endif

CFLAGS ?= -O2 -pipe
CPPFLAGS += $(shell $(PKG_CONFIG) --cflags $(LIBWESTON_PKG) wayland-server)
LDLIBS += $(shell $(PKG_CONFIG) --libs $(LIBWESTON_PKG) wayland-server)

MODULE = kiosk-idle.so

.PHONY: all check clean install

all: $(MODULE)

$(MODULE): kiosk-idle.c
	$(CC) $(CPPFLAGS) $(CFLAGS) -Wall -Wextra -Wno-attributes -Werror \
		-fPIC -shared -Wl,--no-undefined -o $@ $< $(LDLIBS)

check: $(MODULE)
	./tests/headless.sh ./$(MODULE)

install: $(MODULE)
	install -Dm755 $(MODULE) \
		"$(DESTDIR)$(WESTON_MODULE_DIR)/$(MODULE)"

clean:
	$(RM) $(MODULE)
