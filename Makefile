.PHONY: check setup install uninstall update nvim-lock

export USER := $(shell id -un)
STATE_HOME := $(if $(XDG_STATE_HOME),$(XDG_STATE_HOME),$(HOME)/.local/state)
# macOS Make 3.81 needs env to look up commands on the updated PATH.
export PATH := $(PATH):$(HOME)/.nix-profile/bin:$(STATE_HOME)/nix/profile/bin:/run/current-system/sw/bin:/nix/var/nix/profiles/default/bin

existing_config := $(NIX_CONFIG)
define NIX_CONFIG
$(existing_config)
extra-experimental-features = nix-command flakes
endef
export NIX_CONFIG

check:
	env nix fmt .
	env nix run .#statix -- check .
	env nix flake check

setup:
	@sh scripts/setup.sh

install:
ifeq ($(shell uname -s),Darwin)
	# Catch package build failures before switching the system.
	sh scripts/with-host.sh home-manager build --flake .#default --no-out-link
	rebuild=$$(nix build --no-link --print-out-paths .#darwin-rebuild) && \
		sudo "$$rebuild/bin/darwin-rebuild" switch --flake .#default
endif
	sh scripts/with-host.sh home-manager switch --flake .#default

nvim-lock:
	@sh scripts/nvim-lock.sh

uninstall:
	@/bin/sh scripts/uninstall.sh

update:
	@test "$$(git branch --show-current)" = main || { echo "Switch to main before updating." >&2; exit 1; }
	@test -z "$$(git status --porcelain)" || { echo "Commit or stash changes before updating." >&2; exit 1; }
	git pull --ff-only origin main
	$(MAKE) install
