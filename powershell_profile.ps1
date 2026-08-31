# Core Toolchain
#Invoke-Expression (&zoxide init powershell | Out-String)
#Invoke-Expression (&starship init powershell | Out-String)

# Initialize Mise
$env:PATH = "$HOME\.local\bin;" + $env:PATH
Invoke-Expression (& mise activate powershell | Out-String)

# Load Native Completions (Guarded)
if (Get-Command podman -ErrorAction SilentlyContinue) {
    podman completion powershell 2>$null | Out-String | Invoke-Expression
Invoke-Expression (&starship init powershell | Out-String)
}
if (Get-Command mise -ErrorAction SilentlyContinue) {
    mise completion powershell 2>$null | Out-String | Invoke-Expression
}
if (Get-Command opencode -ErrorAction SilentlyContinue) {
    #opencode completion powershell 2>$null | Out-String | Invoke-Expression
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
