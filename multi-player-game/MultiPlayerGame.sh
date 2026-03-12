#!/bin/sh
printf '\033c\033]0;%s\a' MultiPlayerGame
base_path="$(dirname "$(realpath "$0")")"
"$base_path/MultiPlayerGame.x86_64" "$@"
