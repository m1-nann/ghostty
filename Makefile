init:
	@echo You probably want to run "zig build" instead.
.PHONY: init

ZIG ?= $(shell command -v zig-0.15 2>/dev/null || \
	(test -x /opt/homebrew/opt/zig@0.15/bin/zig && echo /opt/homebrew/opt/zig@0.15/bin/zig) || \
	echo zig)

dev:
	$(ZIG) build run
.PHONY: dev

build:
	$(ZIG) build
.PHONY: build

# Install the most recent macOS build to /Applications.
# Does NOT trigger a build — run `make build` or `make dev` first.
APP_BUNDLE ?= $(firstword $(wildcard build/Release/Ghostty.app build/Debug/Ghostty.app))
INSTALL_DIR ?= /Applications

install:
	@if [ -z "$(APP_BUNDLE)" ]; then \
		echo "error: no Ghostty.app found under build/. Run 'make build' first." >&2; \
		exit 1; \
	fi
	@echo "Installing $(APP_BUNDLE) -> $(INSTALL_DIR)/Ghostty.app"
	rm -rf "$(INSTALL_DIR)/Ghostty.app"
	cp -R "$(APP_BUNDLE)" "$(INSTALL_DIR)/Ghostty.app"
.PHONY: install

# glad updates the GLAD loader. To use this, place the generated glad.zip
# in this directory next to the Makefile, remove vendor/glad and run this target.
#
# Generator: https://gen.glad.sh/
glad: vendor/glad
.PHONY: glad

vendor/glad: vendor/glad/include/glad/gl.h vendor/glad/include/glad/glad.h

vendor/glad/include/glad/gl.h: glad.zip
	rm -rf vendor/glad
	mkdir -p vendor/glad
	unzip glad.zip -dvendor/glad
	find vendor/glad -type f -exec touch '{}' +

vendor/glad/include/glad/glad.h: vendor/glad/include/glad/gl.h
	@echo "#include <glad/gl.h>" > $@

clean:
	rm -rf \
		zig-out .zig-cache \
		macos/build \
		macos/GhosttyKit.xcframework
.PHONY: clean
