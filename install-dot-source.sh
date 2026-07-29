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
