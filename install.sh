#!/bin/sh
# Symlink every package directory in ~/dotfiles into $HOME with GNU stow.
# -R (restow) is the same as the old `stow -D; stow`. Links to files that
# were deleted from the repo are left dangling; find them with
#   find ~ -maxdepth 3 -type l ! -exec test -e {} \; -print

DOTFILES=~/dotfiles

cd "$DOTFILES" || exit 1
for dir in */
do
	dir=${dir%/}
	echo "$dir"
	stow -R "$dir"
done
