#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
sandbox=$(mktemp -d)
trap 'rm -rf -- "$sandbox"' EXIT
export HOME="$sandbox" PATH="$sandbox/.local/bin:$PATH"
./install.sh
if ./install.sh 2>/dev/null; then exit 1; fi
picker=$HOME/.local/lib/slurp-smart/build/slurp
cmp build/slurp "$picker"
"$picker" -h >/dev/null
# Simulate the compositor and clipboard in the temporary installation.
cat > "$HOME/.local/bin/hyprctl" <<'MOCK'
#!/bin/bash
case "$2" in
    monitors) echo '[{"activeWorkspace":{"id":1},"specialWorkspace":{"id":0}}]' ;;
    clients) echo '[{"mapped":true,"workspace":{"id":1},"at":[-10,20],"size":[50,60]},
                    {"mapped":true,"workspace":{"id":2},"at":[1,2],"size":[3,4]},
                    {"mapped":true,"hidden":true,"workspace":{"id":1},"at":[1,2],"size":[3,4]}]' ;;
esac
MOCK
cat > "$picker" <<'MOCK'
#!/bin/bash
[[ "$1" == -o && "$(cat)" == "-10,20 50x60" ]] || exit 2
[[ -z "$CANCEL" ]] || exit 1
echo "-10,20 50x60"
MOCK
cat > "$HOME/.local/bin/grim" <<'MOCK'
#!/bin/bash
[[ "$1" == -g && "$2" == "-10,20 50x60" && "$3" == - ]] || exit 1
echo image
MOCK
cat > "$HOME/.local/bin/wl-copy" <<'MOCK'
#!/bin/bash
[[ "$*" == "--type image/png" ]] || exit 1
cat >> "$HOME/clipboard"
MOCK
chmod +x "$HOME"/.local/bin/{hyprctl,grim,wl-copy}
CANCEL= slurp-smart
if CANCEL=1 slurp-smart; then exit 1; fi
[[ $(cat "$HOME/clipboard") == image ]]
echo 'Installation and launcher tests passed'
