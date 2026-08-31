# Core Toolchain (Paths resolve to Nu's native config dir where we cache them)
source ~/.config/nushell/zoxide.nu
use ~/.config/nushell/starship.nu

# Initialize Mise
$env.PATH = ($env.PATH | split row (char esep) | prepend '~/.local/bin' | uniq)
source ~/.config/nushell/mise.nu

# Carapace (Strictly for interactive/human user sessions)
if not ('VSCODE_IPC_HOOK_CLI' in $env) {
    if ('TERM_PROGRAM' in $env) { if $env.TERM_PROGRAM == 'WarpTerminal' { return } }
    if ('TERM' in $env) { if $env.TERM == 'dumb' { return } }
    
    $env.CARAPACE_BRIDGES = ''
    source ~/.config/nushell/carapace.nu
}
