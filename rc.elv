# Core Toolchain
eval (zoxide init elvish | slurp)
eval (starship init elvish | slurp)

# Initialize Mise
set paths = [ ~/.local/bin $@paths ]
eval (mise activate elvish | slurp)

# Carapace (Strictly for interactive/human user sessions)
if (and (== $E:VSCODE_IPC_HOOK_CLI "") (!= $E:TERM_PROGRAM "WarpTerminal") (!= $E:TERM "dumb")) {
    set-env CARAPACE_BRIDGES ''
    eval (carapace _carapace elvish | slurp)
}
