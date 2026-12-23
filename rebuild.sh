#!/usr/bin/env bash
set -euo pipefail
# path: avoids opening this repo as a Git flake, which current Nix builds
# cannot do while the repository uses SHA-256 object IDs.
nh os switch "path:$PWD"
