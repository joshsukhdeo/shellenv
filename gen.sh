#!/usr/bin/env bash
set -e
export PATH="$HOME/.local/bin:$PATH"

ENV_DIR="$HOME/projects/shellenv"
echo "[*] Scaffolding centralized environment directory at $ENV_DIR..."
mkdir -p "$ENV_DIR"

# ---------------------------------------------------------
# 1. BASH
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/bashrc"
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
EOF

# ---------------------------------------------------------
# 2. ZSH
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/zshrc"
# Core Toolchain
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"

# Initialize Mise
export PATH="$HOME/.local/bin:$PATH"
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
EOF

# ---------------------------------------------------------
# 3. POWERSHELL
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/powershell_profile.ps1"
# Core Toolchain
Invoke-Expression (&zoxide init powershell | Out-String)
Invoke-Expression (&starship init powershell | Out-String)

# Initialize Mise
$env:PATH = "$HOME\.local\bin;" + $env:PATH
Invoke-Expression (& mise activate powershell | Out-String)

# Load Native Completions (Guarded)
if (Get-Command podman -ErrorAction SilentlyContinue) {
    podman completion powershell 2>$null | Out-String | Invoke-Expression
}
if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise completion powershell 2>$null | Out-String | Invoke-Expression
}
if (Get-Command opencode -ErrorAction SilentlyContinue) {
    opencode completion powershell 2>$null | Out-String | Invoke-Expression
}
if (Get-Command codex -ErrorAction SilentlyContinue) {
    codex completion powershell 2>$null | Out-String | Invoke-Expression
}

# Carapace (Strictly for interactive/human user sessions)
$TermProgram = [Environment]::GetEnvironmentVariable("TERM_PROGRAM")
$Term = [Environment]::GetEnvironmentVariable("TERM")
$VscodeHook = [Environment]::GetEnvironmentVariable("VSCODE_IPC_HOOK_CLI")

if ([string]::IsNullOrEmpty($VscodeHook) -and $TermProgram -ne "WarpTerminal" -and $Term -ne "dumb") {
    [Environment]::SetEnvironmentVariable("CARAPACE_BRIDGES", "")
    carapace _carapace powershell | Out-String | Invoke-Expression
}
EOF

# ---------------------------------------------------------
# 4. FISH
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/config.fish"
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
EOF

# ---------------------------------------------------------
# 5. NUSHELL
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/config.nu"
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
EOF

# ---------------------------------------------------------
# 6. ELVISH
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/rc.elv"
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
EOF

# ---------------------------------------------------------
# 7. XONSH
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/xonshrc"
# Core Toolchain
execx($(zoxide init xonsh), 'exec', __xonsh__.env, __xonsh__.ctx)
execx($(starship init xonsh), 'exec', __xonsh__.env, __xonsh__.ctx)

# Initialize Mise
__xonsh__.env['PATH'].insert(0, f"{__xonsh__.env.get('HOME')}/.local/bin")
execx($(mise activate xonsh), 'exec', __xonsh__.env, __xonsh__.ctx)

# Carapace (Strictly for interactive/human user sessions)
if not __xonsh__.env.get('VSCODE_IPC_HOOK_CLI') and __xonsh__.env.get('TERM_PROGRAM') != 'WarpTerminal' and __xonsh__.env.get('TERM') != 'dumb':
    __xonsh__.env['CARAPACE_BRIDGES'] = ''
    execx($(carapace _carapace xonsh), 'exec', __xonsh__.env, __xonsh__.ctx)
EOF

# ---------------------------------------------------------
# 8. INSTALLER / DOT-SOURCE SCRIPT
# ---------------------------------------------------------
cat << 'EOF' > "$ENV_DIR/install-dot-source.sh"
#!/usr/bin/env bash
set -e

BASE_DIR="$HOME/projects/shellenv"

echo "[*] Verifying target configuration directories..."
mkdir -p ~/.config/powershell ~/.config/fish ~/.config/nushell ~/.config/elvish

# Idempotent dot-source injection function
inject_source() {
    local target_file="$1"
    local source_cmd="$2"
    
    # Touch the file if it doesn't exist so we can append to it
    touch "$target_file"
    
    # Check if we already injected our payload
    if ! grep -Fq "$source_cmd" "$target_file"; then
        echo -e "\n# Load custom shellenv toolchain" >> "$target_file"
        echo "$source_cmd" >> "$target_file"
        echo "[+] Appended dot-source to $target_file"
    else
        echo "[-] Dot-source already exists in $target_file (Skipping)"
    fi
}

echo "[*] Injecting source commands..."

# Bash
inject_source ~/.bashrc "source \"$BASE_DIR/bashrc\""
# Zsh
inject_source ~/.zshrc "source \"$BASE_DIR/zshrc\""
# PowerShell
inject_source ~/.config/powershell/Microsoft.PowerShell_profile.ps1 ". \"$BASE_DIR/powershell_profile.ps1\""
# Fish
inject_source ~/.config/fish/config.fish "source \"$BASE_DIR/config.fish\""
# Nushell
inject_source ~/.config/nushell/config.nu "source \"$BASE_DIR/config.nu\""
# Elvish
inject_source ~/.config/elvish/rc.elv "eval (slurp < \"$BASE_DIR/rc.elv\")"
# Xonsh
inject_source ~/.xonshrc "source \"$BASE_DIR/xonshrc\""

echo "[*] Dynamically generating Nushell cache hooks natively..."
zoxide init nushell > ~/.config/nushell/zoxide.nu 2>/dev/null || true
starship init nushell --print > ~/.config/nushell/starship.nu 2>/dev/null || true
mise activate nushell > ~/.config/nushell/mise.nu 2>/dev/null || true
carapace _carapace nushell > ~/.config/nushell/carapace.nu 2>/dev/null || true

echo "[*] Dot-source environment orchestration complete."
echo "[*] Note: Reload your terminal or run 'exec bash' to apply."
EOF

chmod +x "$ENV_DIR/install-dot-source.sh"

echo "[*] Configs generated successfully in $ENV_DIR."
echo "[*] Executing install-dot-source.sh now..."
"$ENV_DIR/install-dot-source.sh"