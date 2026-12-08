# anitube - install the script and its manual page.

PREFIX  ?= /usr/local
BINDIR  ?= $(PREFIX)/bin
MANDIR  ?= $(PREFIX)/share/man/man1

# User configuration, created on install only when it does not already exist.
# Under sudo, use the invoking user's home instead of root's.
SUDO_HOME := $(shell getent passwd '$(SUDO_USER)' 2>/dev/null | cut -d: -f6)
CONFIG_HOME ?= $(if $(SUDO_USER),$(if $(SUDO_HOME),$(SUDO_HOME)/.config,$(HOME)/.config),$(if $(XDG_CONFIG_HOME),$(XDG_CONFIG_HOME),$(HOME)/.config))
CONFIG_DIR  ?= $(CONFIG_HOME)/anitube
CONFIG_FILE ?= $(CONFIG_DIR)/config

.DEFAULT_GOAL := help

.PHONY: help install install-script install-man install-config uninstall clean check

help:
	@printf '%s\n' \
		'anitube installation' \
		'' \
		'  make install         Install anitube, its manual page and default config' \
		'  make install-script  Install only the anitube executable' \
		'  make install-man     Install only the manual page' \
		'  make install-config  Install the default config (kept if it already exists)' \
		'  make uninstall       Remove the installed files (leaves the config)' \
		'  make check           Check dependencies and script syntax' \
		'  make clean           Remove local build artifacts' \
		'' \
		'Variables (current values):' \
		'  PREFIX      $(PREFIX)' \
		'  BINDIR      $(BINDIR)' \
		'  MANDIR      $(MANDIR)' \
		'  CONFIG_DIR  $(CONFIG_DIR)' \
		'' \
		'Install system-wide with: sudo make install'

install: install-script install-man install-config

install-script:
	install -d '$(BINDIR)'
	install -m 755 anitube '$(BINDIR)/anitube'
	@printf 'Installed %s\n' '$(BINDIR)/anitube'

install-man:
	install -d '$(MANDIR)'
	install -m 644 man/anitube.1 '$(MANDIR)/anitube.1'
	@printf 'Installed %s\n' '$(MANDIR)/anitube.1'

install-config:
	@dir='$(CONFIG_DIR)'; file='$(CONFIG_FILE)'; parent=`dirname "$$dir"`; \
	uid='$(SUDO_UID)'; gid='$(SUDO_GID)'; owner='$(SUDO_USER)'; \
	if [ -z "$$dir" ]; then \
		printf 'Error: CONFIG_DIR is empty\n' >&2; exit 1; \
	fi; \
	if [ -n "$$owner" ]; then \
		[ -n "$$uid" ] || uid=`id -u "$$owner" 2>/dev/null || true`; \
		[ -n "$$gid" ] || gid=`id -g "$$owner" 2>/dev/null || true`; \
	fi; \
	if [ -f "$$file" ]; then \
		printf 'Kept existing config %s\n' "$$file"; \
		exit 0; \
	fi; \
	if [ ! -d "$$parent" ]; then install -d -m 700 "$$parent"; fi; \
	if [ ! -d "$$dir" ]; then install -d -m 700 "$$dir"; fi; \
	if [ -n "$$uid" ] && [ -n "$$gid" ]; then \
		chown "$$uid:$$gid" "$$dir"; \
		case "$$parent" in '$(SUDO_HOME)'/*|'$(SUDO_HOME)') chown "$$uid:$$gid" "$$parent" ;; esac; \
	fi; \
	install -m 600 config.example "$$file"; \
	if [ -n "$$uid" ] && [ -n "$$gid" ]; then chown "$$uid:$$gid" "$$file"; fi; \
	printf 'Installed default config %s\n' "$$file"

uninstall:
	rm -f '$(BINDIR)/anitube' '$(MANDIR)/anitube.1'
	@printf 'Removed %s and %s\n' '$(BINDIR)/anitube' '$(MANDIR)/anitube.1'

clean:
	rm -f anitube.tmp anitube.bak man/*.tmp
	@printf 'Cleaned local build artifacts\n'

check:
	@missing=0; \
	bash -n anitube && printf '  ok       script syntax\n' || missing=1; \
	for cmd in fzf jq python3; do \
		if command -v "$$cmd" >/dev/null 2>&1; then \
			printf '  ok       %s\n' "$$cmd"; \
		else \
			printf '  MISSING  %s\n' "$$cmd"; \
			missing=1; \
		fi; \
	done; \
	if command -v curl-impersonate >/dev/null 2>&1; then \
		printf '  ok       curl-impersonate (preferred)\n'; \
	elif command -v curl >/dev/null 2>&1; then \
		printf '  ok       curl\n'; \
	else \
		printf '  MISSING  curl (or curl-impersonate)\n'; \
		missing=1; \
	fi; \
	if command -v mpv >/dev/null 2>&1; then \
		printf '  ok       mpv\n'; \
	elif command -v mpv.exe >/dev/null 2>&1; then \
		printf '  ok       mpv.exe (WSL)\n'; \
	else \
		printf '  MISSING  mpv (or mpv.exe on WSL)\n'; \
		missing=1; \
	fi; \
	exit $$missing
