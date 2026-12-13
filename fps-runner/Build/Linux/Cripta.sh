#!/bin/sh
printf '\033c\033]0;%s\a' FPS-Runner
base_path="$(dirname "$(realpath "$0")")"
"$base_path/Cripta.x86_64" "$@"
