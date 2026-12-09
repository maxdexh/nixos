#!/usr/bin/env bash

# docker pull docker.io/nixos/nix:latest
docker run --rm \
  -v "$PWD:/workspace" \
  -v "$PWD/docker-output:/output" \
  -w /workspace \
  nixos/nix:latest \
  sh -c '
    nix --extra-experimental-features "nix-command flakes" \
      build .#systemBuilds.docker-aarch --no-link --print-out-paths \
      > /tmp/build-output

    cp -L "$(cat /tmp/build-output)/tarball/*" /output/
  '
