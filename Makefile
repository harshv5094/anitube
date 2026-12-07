# anitube - install the script and its manual page.

PREFIX  ?= /usr/local
BINDIR  ?= $(PREFIX)/bin
MANDIR  ?= $(PREFIX)/share/man/man1

.DEFAULT_GOAL := help

.PHONY: help install install-script install-man uninstall clean check

help:
	@printf '%s\n' \
		'anitube installation' \
		'' \
		'  make install         Install anitube and its manual page' \
		'  make install-script  Install only the anitube executable' \
		'  make install-man     Install only the manual page' \
		'  make uninstall       Remove the installed files' \
		'  make check           Check dependencies and script syntax' \
		'  make clean           Remove local build artifacts' \
		'' \
		'Variables (current values):' \
		'  PREFIX   $(PREFIX)' \
		'  BINDIR   $(BINDIR)' \
		'  MANDIR   $(MANDIR)' \
		'' \
		'Install system-wide with: sudo make install'

install: install-script install-man

install-script:
	install -d '$(BINDIR)'
	install -m 755 anitube '$(BINDIR)/anitube'
	@printf 'Installed %s\n' '$(BINDIR)/anitube'

install-man:
	install -d '$(MANDIR)'
	install -m 644 man/anitube.1 '$(MANDIR)/anitube.1'
	@printf 'Installed %s\n' '$(MANDIR)/anitube.1'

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
