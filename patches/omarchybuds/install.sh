#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
bin="$HOME/.local/bin"
units="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
files=(galaxybudsd galaxybudsctl galaxybudsd.service)
paths=("$bin/galaxybudsd" "$bin/galaxybudsctl" "$units/galaxybudsd.service")
for i in "${!files[@]}"; do
    if [[ ! -f build/${files[i]} ]]; then
        echo 'Run ./build.sh first.' >&2
        exit 1
    fi
    if [[ -e ${paths[i]} || -L ${paths[i]} ]]; then
        echo "Refusing to overwrite ${paths[i]}" >&2
        exit 1
    fi
done

mkdir -p -- "$bin" "$units"
for i in "${!files[@]}"; do
    mode=755
    if [[ ${files[i]} == *.service ]]; then mode=644; fi
    (
        tmp=$(mktemp -d "$(dirname -- "${paths[i]}")/.buds.XXXXXXXX")
        trap 'rm -rf -- "$tmp"' EXIT
        install -m "$mode" "build/${files[i]}" "$tmp/file"
        ln -T -- "$tmp/file" "${paths[i]}"
    )
done
echo 'Installed the binaries and user unit. The service has not been started.'
