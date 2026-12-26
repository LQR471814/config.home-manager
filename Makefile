HOST := $(shell hostname | grep -qi desktop && echo desktop || echo laptop)
PROFILE := lqr471814-$(HOST)

.PHONY: switch news lint fmt check-graphical pi-containers
switch:
	home-manager switch -b backup --flake .#$(PROFILE) || \
		([ -n "$$WAYLAND_DISPLAY" ] && which notify-send && notify-send "Nix: home-manager switch failed." -t 3000)
	rm -rf ~/.cache/tofi-compgen
	[ -n "$$WAYLAND_DISPLAY" ] && which notify-send && notify-send "Nix: home-manager switch complete." -t 3000 || true

news:
	home-manager news --flake .#$(PROFILE)

lint: check-graphical
	statix check

# Fails if a module outside laptop/graphical-shell sets a graphical-session
# option (see src/lib/check-graphical.nix and AGENTS.md). Heuristic, not a proof.
check-graphical:
	nix eval --impure --raw -f src/lib/check-graphical.nix

fmt:
	nix fmt

pi-containers:
	podman build -f ./Containerfile.pi-ubuntu -t pi-ubuntu
