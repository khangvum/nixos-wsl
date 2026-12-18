#!/usr/bin/env bash
set -euo pipefail

readonly DOTFILES_PATH="/etc/nixos/.dotfiles"

# Ensure required local secrets are ready before applying the configuration.
for secret in password ssh; do
    if [[ ! -s "$DOTFILES_PATH/secrets/$secret" ]]; then
        printf 'Missing or empty secret file: %s/secrets/%s\n' "$DOTFILES_PATH" "$secret" >&2
        printf 'Copy the corresponding .template file and fill it in before applying.\n' >&2
        exit 1
    fi
done

# Apply the system-wide configuration.
sudo nixos-rebuild switch --flake "$DOTFILES_PATH"

# Apply the user configuration with Home Manager.
if command -v home-manager >/dev/null 2>&1; then
    home-manager switch --flake "$DOTFILES_PATH"
else
    nix run github:nix-community/home-manager/release-26.11 -- \
        switch --flake "$DOTFILES_PATH"
fi
