#!/bin/sh
# Link bin/cableshot into a folder on your PATH (default ~/bin).
set -e
dest="${1:-$HOME/bin}"
src="$(cd "$(dirname "$0")" && pwd)/bin/cableshot"
mkdir -p "$dest"
ln -sf "$src" "$dest/cableshot"
echo "linked $dest/cableshot -> $src"
case ":$PATH:" in *":$dest:"*) ;; *) echo "note: $dest is not on your PATH; add it to your shell profile";; esac
