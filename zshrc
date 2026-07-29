# Core Toolchain
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"
eval "$(zellij setup --generate-auto-start zsh)"

# Initialize Mise
eval "$(mise activate zsh)"

# Load Native Completions
command -v podman >/dev/null && source <(podman completion zsh 2>/dev/null) || true
command -v mise >/dev/null && source <(mise completion zsh 2>/dev/null) || true
command -v opencode >/dev/null && source <(opencode completion zsh 2>/dev/null) || true
command -v codex >/dev/null && source <(codex completion zsh 2>/dev/null) || true

# Carapace (Strictly for interactive/human user sessions)
if [[ -z "$VSCODE_IPC_HOOK_CLI" && "$TERM_PROGRAM" != "WarpTerminal" && "$TERM" != "dumb" ]]; then
    export CARAPACE_BRIDGES=''
    source <(carapace _carapace zsh)
fi
