# Windows PowerShell Profile Placeholder
# To enable on Windows, source this file from $PROFILE:
#   if (Test-Path "$HOME\.config\windows\Microsoft.PowerShell_profile.ps1") { . "$HOME\.config\windows\Microsoft.PowerShell_profile.ps1" }

function tssh {
    param(
        [Parameter(Mandatory = $true, Position = 0)]
        [string]$HostName,

        [Parameter(Mandatory = $false, Position = 1)]
        [string]$Session = "main"
    )
    ssh -t $HostName "tmux new-session -A -s $Session"
}
