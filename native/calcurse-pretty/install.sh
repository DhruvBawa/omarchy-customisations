#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
config=${XDG_CONFIG_HOME:-$HOME/.config}
[[ -x build/calcurse-pretty ]] || { echo 'Run ./build.sh first.' >&2; exit 1; }
sources=(build/calcurse-pretty popup-tmux.conf post-save weekly-tasks.example.json)
targets=("$HOME/.local/libexec/calcurse-pretty" "$config/calcurse/popup-tmux.conf"
         "$config/calcurse/hooks/post-save" "$config/calcurse/weekly-tasks.json")
for file in bin/calcurse-{google,weekly-tasks,popup-q,popup-weekly-add}; do
    sources+=("$file")
    targets+=("$HOME/.local/$file")
done
for file in systemd/*; do
    sources+=("$file")
    targets+=("$config/systemd/user/${file##*/}")
done
for path in "${targets[@]}"; do
    if [[ -e "$path" || -L "$path" ]]; then
        echo "Already exists: $path" >&2
        exit 1
    fi
done
for i in "${!sources[@]}"; do
    mode=600
    if [[ -x ${sources[i]} ]]; then mode=700; fi
    install -Dm"$mode" "${sources[i]}" "${targets[i]}"
done
