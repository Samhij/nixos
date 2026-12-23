#!/usr/bin/env bash
set -euo pipefail

# Resolve ~/nixos -> /etc/nixos. Nix rejects a path flake whose source is a symlink.
repo_root="$(cd "$(dirname "$(readlink -f "$0")")" && pwd -P)"

# path: avoids opening this repo as a Git flake, which current Nix builds
# cannot do while the repository uses SHA-256 object IDs.
nh os switch "path:$repo_root"
