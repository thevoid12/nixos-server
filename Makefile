#
#   make deploy      pull the pushed config on maya and switch to it
#   make dry         build the config on maya without switching (no sudo)
#   make rollback    go back to the previous generation
#   make check       read-only hardware and settings check
#   make status      generation, failed units 
#   make reboot      reboot maya
#   make ssh         open a shell on maya
#
# HOST is the SSH alias in ~/.ssh/config. Override: make deploy HOST=maya-lan

HOST ?= maya
REPO ?= ~/nixos-server
SSH  := ssh -t $(HOST)

.PHONY: deploy dry rollback check status reboot ssh pushed

# Refuse to deploy if the Mac has commits that are not on GitHub,
# because maya only gets what is pushed.
pushed:
	@git fetch -q origin
	@if [ "$$(git rev-parse HEAD)" != "$$(git rev-parse @{u})" ]; then \
	  echo "local HEAD is not the same as $$(git rev-parse --abbrev-ref @{u}): push (or pull) first"; exit 1; fi

deploy: pushed
	$(SSH) 'cd $(REPO) && git pull --ff-only && sudo nixos-rebuild switch'

dry:
	$(SSH) 'cd $(REPO) && git pull --ff-only && nixos-rebuild dry-build'

rollback:
	$(SSH) 'sudo nixos-rebuild switch --rollback'

check:
	ssh $(HOST) 'bash -s' < hardware/check.sh

status:
	@ssh $(HOST) 'echo "generation: $$(readlink /nix/var/nix/profiles/system)"; \
	  echo "commit:     $$(git -C $(REPO) log --oneline -1)"; \
	  echo "system:     $$(systemctl is-system-running)"; \
	  systemctl --failed --no-legend --no-pager; \
	  echo; tailscale status 2>/dev/null || echo "tailscale: not logged in"'

reboot:
	$(SSH) 'sudo systemctl reboot'

ssh:
	ssh $(HOST)
