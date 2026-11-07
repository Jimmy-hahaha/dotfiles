#!/usr/bin/env bash
# Symlink the configs in this repo into ~/.config.
#
#   ./install.sh              # everything
#   ./install.sh nvim waybar  # only these entries
#
# Existing targets are moved aside to <name>.pre-dotfiles (never deleted).

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"

# Every top-level entry in the repo that maps 1:1 into ~/.config.
ENTRIES=(
	alacritty btop environment.d fcitx5 fish glow
	gtk-3.0 gtk-4.0 kitty mako menus mpv niri nvim
	pacman qt5ct qt6ct superfile systemd vinput waybar
	xdg-desktop-portal zsh
	mimeapps.list starship.toml QtProject.conf
)

if [[ $# -gt 0 ]]; then
	SELECTED=("$@")
else
	SELECTED=("${ENTRIES[@]}")
fi

mkdir -p "$DEST"

for name in "${SELECTED[@]}"; do
	src="$REPO/$name"
	dst="$DEST/$name"

	if [[ ! -e "$src" ]]; then
		printf '  skip   %s (not in repo)\n' "$name"
		continue
	fi

	# Already points at this repo: nothing to do.
	if [[ -L "$dst" && "$(readlink -f "$dst")" == "$(readlink -f "$src")" ]]; then
		printf '  ok     %s\n' "$name"
		continue
	fi

	# Back up whatever is there (file, dir, or a symlink to somewhere else).
	if [[ -e "$dst" || -L "$dst" ]]; then
		mv -- "$dst" "$dst.pre-dotfiles-$STAMP"
		printf '  backup %s -> %s.pre-dotfiles-%s\n' "$name" "$name" "$STAMP"
	fi

	ln -s -- "$src" "$dst"
	printf '  link   %s -> %s\n' "$dst" "$src"
done

echo
echo "Done. Restart niri (niri msg action quit / log back in) for WM changes to take effect."
