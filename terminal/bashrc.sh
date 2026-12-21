# Source after Omarchy's Bash defaults.
codex-personal() {
    CODEX_HOME="$HOME/.codex" codex "$@"
}

codexwork() {
    CODEX_HOME="$HOME/.codex-work" codex "$@"
}

# Load project environments only when direnv is installed.
if command -v direnv >/dev/null; then
    eval "$(direnv hook bash)"
fi
