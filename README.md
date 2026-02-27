# Postgres Practice

This repository contains demo nix code for spinning up a podman container built with Nix and running on NixOS within podman.

To run: `nix run .#load` to load the built images to your podman.
Then run: `nix run .#compose -- up` to bring the compose up, and down to take it down.

Alternatively, with direnv, simply run:
- `load_images` then
- `compose up`

This will build prebuilt postgres images with the sample data then spin it up on local port `54321`.

Default user: `postgres:password`
