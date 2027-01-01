#!/bin/sh
# Link bin/devshot into a folder on your PATH (default ~/bin).
set -e
dest="${1:-$HOME/bin}"
src="$(cd "$(dirname "$0")" && pwd)/bin/devshot"
mkdir -p "$dest"
ln -sf "$src" "$dest/devshot"
echo "linked $dest/devshot -> $src"
case ":$PATH:" in *":$dest:"*) ;; *) echo "note: $dest is not on your PATH; add it to your shell profile";; esac
