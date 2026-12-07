#!/bin/sh
# Link dotfiles into $HOME with GNU stow.
#
#   ./install.sh              the core packages (what every machine wants)
#   ./install.sh i3 x ...     the core packages plus the ones named
#   ./install.sh -a           every package
#
# --no-folding makes stow create real directories and link only files.
# Without it, a directory that doesn't exist yet (~/.config, ~/.task,
# ~/.ssh) becomes one symlink into this repo, and everything programs later
# write there (data, private keys) lands in the repo.
#
# Packages install with ./packages.sh.

CORE="bash misc nvim ssh taskwarrior tmux vim"

if ! command -v stow >/dev/null 2>&1; then
	echo "stow isn't installed: run ./packages.sh first" >&2
	exit 1
fi

DOTFILES=$(cd "$(dirname "$0")" && pwd)
cd "$DOTFILES" || exit 1

if [ "$1" = "-a" ]; then
	PKGS=$(ls -d */ | tr -d /)
else
	PKGS="$CORE $*"
fi

status=0
for pkg in $PKGS
do
	if [ ! -d "$pkg" ]; then
		echo "no such package: $pkg" >&2
		status=1
		continue
	fi
	echo "$pkg"
	stow --no-folding -R -t "$HOME" "$pkg" || status=1
done

# Per-machine files: never in the repo, sourced if present. Create the
# ones whose absence would be an error.
case " $PKGS " in
*" taskwarrior "*)
	mkdir -p ~/.task
	[ -e ~/.task/taskd.rc ] || cat > ~/.task/taskd.rc <<EOF
# Taskwarrior sync settings for this machine (not in the dotfiles repo).
#taskd.certificate=$HOME/.task/james_pace.cert.pem
#taskd.key=$HOME/.task/james_pace.key.pem
#taskd.ca=$HOME/.task/ca.cert.pem
#taskd.server=jagular.pacehouse.com:53589
#taskd.credentials=ORG/USER/KEY
EOF
	;;
esac

exit $status
