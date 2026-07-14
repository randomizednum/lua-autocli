.PHONY: install

PREFIX?=/usr/local

install:
	mkdir -p $(PREFIX)/share/lua/5.1
	install -m 644 autocli.lua $(PREFIX)/share/lua/5.1
