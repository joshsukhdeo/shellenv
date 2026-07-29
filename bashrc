# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# Core Toolchain
eval "$(zoxide init bash)"
eval "$(starship init bash)"
eval "$(zellij setup --generate-auto-start bash)"

export PATH="$HOME/.cargo/bin:$PATH"


# Initialize Mise
eval "$(mise activate bash)"

# Carapace (Strictly for interactive/human user sessions)
if [[ -z "$VSCODE_IPC_HOOK_CLI" && "$TERM_PROGRAM" != "WarpTerminal" && "$TERM" != "dumb" ]]; then
    # Use bash-completion, if available, and avoid double-sourcing
[[ $PS1 &&
  ! ${BASH_COMPLETION_VERSINFO:-} &&
  -f /usr/share/bash-completion/bash_completion ]] &&
    . /usr/share/bash-completion/bash_completion
    export CARAPACE_BRIDGES='fish,zsh,bash,argcomplete,inshellisenseS'
    source <(carapace _carapace bash)

    # Load Native Completions
    command -v podman >/dev/null && source <(podman completion bash 2>/dev/null) || true
    command -v mise >/dev/null && source <(mise completion bash 2>/dev/null) || true
    command -v opencode >/dev/null && source <(opencode completion bash 2>/dev/null) || true
    command -v codex >/dev/null && source <(codex completion bash 2>/dev/null) || true

fi