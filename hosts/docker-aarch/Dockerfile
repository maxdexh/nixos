FROM nixos/nix:latest

# RUN nix-channel --update
RUN git clone https://github.com/maxdexh/nixos /etc/nixos
RUN nix-shell -p nixos-rebuild --run "nixos-rebuild switch --flake /etc/nixos#docker-aarch"

WORKDIR /workspace
