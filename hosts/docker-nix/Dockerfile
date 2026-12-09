FROM nixos/nix:latest

# RUN nix-channel --update
RUN git clone https://github.com/maxdexh/nixos /etc/nixos

RUN id && \
    ls -ld /etc && \
    ls -l /etc/passwd /etc/shadow /etc/group

USER root
RUN nix-shell -p shadow --run "useradd -m max"

USER max
RUN nix-shell -p home-manager --run "home-manager switch --flake /etc/nixos#max@docker-nix-aarch"

WORKDIR /workspace
