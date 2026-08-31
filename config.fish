if status is-interactive
    # Core Toolchain
    zoxide init fish | source
    starship init fish | source

    # Initialize Mise
    fish_add_path $HOME/.local/bin
    mise activate fish | source

    # Load Native Completions
    if type -q podman; podman completion fish | source; end
    if type -q mise; mise completion fish | source; end

    # Carapace (Strictly for interactive/human user sessions)
    if test -z "$VSCODE_IPC_HOOK_CLI"; and test "$TERM_PROGRAM" != "WarpTerminal"; and test "$TERM" != "dumb"
        set -x CARAPACE_BRIDGES ''
        carapace _carapace fish | source
    end
end
