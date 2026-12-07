#!/bin/sh
# Install the packages these dotfiles expect, for whatever OS this is.
#
#   ./packages.sh            command-line tools (every machine)
#   ./packages.sh -d         ...plus the X desktop (i3/bspwm, rofi, urxvt...)
#   ./packages.sh -n         print the install command; don't run it
#
# Then: ./install.sh

desktop=""
dryrun=""
while getopts dn opt; do
	case $opt in
	d) desktop=1 ;;
	n) dryrun=1 ;;
	*) sed -n '2,8s/^# \{0,1\}//p' "$0"; exit 2 ;;
	esac
done

# Common names; per-OS differences are patched in below.
CLI="bash bash-completion git stow fzf zoxide tmux vim neovim less"
TASK="taskwarrior"
DESKTOP="i3 i3status bspwm sxhkd rofi dunst feh rxvt-unicode"

os=$(uname -s)
if [ "$os" = FreeBSD ]; then
	# less is in base; curl isn't, but things like cheat.sh want it
	CLI="$(echo "$CLI" | sed 's/ less$//') curl"
	TASK="taskwarrior"
	DESKTOP="$DESKTOP xrandr"
	install="pkg install -y"
elif [ "$os" = Darwin ]; then
	DESKTOP=""
	TASK="task"
	install="brew install"
elif [ -r /etc/os-release ]; then
	. /etc/os-release
	like=" $ID $ID_LIKE "
	case $like in
	*" debian "*|*" ubuntu "*)
		CLI="$CLI curl"
		install="apt-get install -y"
		;;
	*" fedora "*|*" rhel "*)
		CLI="$(echo "$CLI" | sed 's/\bvim\b/vim-enhanced/') curl"
		TASK="task"
		install="dnf install -y"
		;;
	*" arch "*)
		CLI="$CLI curl"
		TASK="task"
		DESKTOP="$(echo "$DESKTOP" | sed 's/\bi3\b/i3-wm/')"
		install="pacman -S --needed --noconfirm"
		;;
	*)
		echo "Don't know how to install packages on '$ID'." >&2
		exit 1
		;;
	esac
	# No X desktop inside WSL
	if grep -qi microsoft /proc/version 2>/dev/null && [ -n "$desktop" ]; then
		echo "WSL: skipping the desktop packages." >&2
		desktop=""
	fi
else
	echo "Don't know this OS: $os" >&2
	exit 1
fi

pkgs="$CLI $TASK"
[ -n "$desktop" ] && pkgs="$pkgs $DESKTOP"

# Root or sudo/doas (brew must not run as root)
sudo=""
if [ "$os" != Darwin ] && [ "$(id -u)" -ne 0 ]; then
	if command -v sudo >/dev/null; then sudo="sudo"
	elif command -v doas >/dev/null; then sudo="doas"
	else echo "Need root, sudo or doas." >&2; exit 1
	fi
fi

case $install in
apt-get*) [ -z "$dryrun" ] && $sudo apt-get update ;;
esac

echo "$sudo $install $pkgs"
[ -n "$dryrun" ] && exit 0

# One go is fastest; if a name doesn't exist on this release, fall back to
# one at a time so the rest still install.
# shellcheck disable=SC2086
if ! $sudo $install $pkgs; then
	echo "Retrying one package at a time..." >&2
	failed=""
	for p in $pkgs; do
		$sudo $install "$p" || failed="$failed $p"
	done
	[ -n "$failed" ] && echo "Could not install:$failed" >&2
fi

echo
echo "Next: ./install.sh   (add packages by name, e.g. ./install.sh i3 x)"
