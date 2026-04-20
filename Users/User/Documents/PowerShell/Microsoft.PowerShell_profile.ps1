Import-Module "$HOME\winwal\winwal.psm1"

# ENVIRONMENT VARIABLES
$Env:EDITOR = "nvim"
$Env:VISUAL = "nvim"



# Redirects to current user folder if started from System32 
if ($PWD.Path -eq "$env:WINDIR\System32") {
    Set-Location $HOME
}



# WINWAL AND OH-MY-POSH THEMES
# OH-MY-POSH THEME: 
$ompTheme = "distrous-windows-11"

# OH-MY-POSH THEMES PATH:
$ompPath = "$HOME\.config\oh-my-posh\themes\$($ompTheme).omp.json"

# WINWAL OH-MY-POSH TEMPLATES PATH:
# (Remember to use valid file names, following this "posh-wal-NAME.omp.json" convention, if using custom templates)
$walTemplatePath = "$HOME\.cache\wal\posh-wal-$($ompTheme).omp.json"

# Fallback to the oh-my-posh base theme if a wal template is not found
$finalConfig = if (Test-Path $walTemplatePath) { $walTemplatePath } else { $ompPath }

# Oh-my-posh init
oh-my-posh init pwsh --config "$finalConfig" | Invoke-Expression



# TERMINAL ICONS
if ($Host.Name -eq "ConsoleHost" -or $Host.Name -eq "Visual Studio Code Host") {
    Import-Module -Name Terminal-Icons -ErrorAction SilentlyContinue
    
    # Fixes Terminal-Icons file name background color
    if ($PSStyle) {
        $PSStyle.FileInfo.Directory = "`e[38;2;255;255;255m"
    }
}
