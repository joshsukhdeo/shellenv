# Core Toolchain
eval "$(zoxide init bash)"
eval "$(starship init bash)"

# Initialize Mise
export PATH="$HOME/.local/bin:$PATH"
eval "$(mise activate bash)"

# Load Native Completions
command -v podman >/dev/null && source <(podman completion bash 2>/dev/null) || true
command -v mise >/dev/null && source <(mise completion bash --include-bash-completion-lib 2>/dev/null) || true
command -v opencode >/dev/null && source <(opencode completion bash 2>/dev/null) || true
command -v codex >/dev/null && source <(codex completion bash 2>/dev/null) || true

# Carapace (Strictly for interactive/human user sessions)
if [[ -z "$VSCODE_IPC_HOOK_CLI" && "$TERM_PROGRAM" != "WarpTerminal" && "$TERM" != "dumb" ]]; then
    export CARAPACE_BRIDGES=''
    source <(carapace _carapace bash)
fi
