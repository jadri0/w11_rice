$LogFile = "$env:USERPROFILE\setup-log.txt"

function Log {
    param([string]$msg)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $line = "[$timestamp] $msg"
    Write-Host $msg
    Add-Content -Path $LogFile -Value $line
}

Log "Starting setup..."

# -------- Check for winget --------
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Log "winget is NOT installed."
    Log "Install it from: https://aka.ms/getwinget"
    exit 1
}

Log "winget detected."

# -------- Check installed --------
function Is-WingetInstalled($id) {
    if (-not $id) { return $false }
    $result = winget list --id $id -e --source winget 2>$null
    return $result -match $id
}

# -------- Generic installer --------
function Install-Winget($id, $name, $url="") {

    if (Is-WingetInstalled $id) {
        Log "$name already installed. Skipping."
        return
    }

    Log "Installing $name ($id)..."

    $output = winget install --id $id -e --source winget `
        --accept-package-agreements `
        --accept-source-agreements `
        --silent 2>&1

    if ($LASTEXITCODE -eq 0 -or $output -match "No available upgrade found") {
        Log "$name installed or already up to date."
    } else {
        Log "Failed to install $name"
        if ($url) { Log "Download manually: $url" }
    }
}



# -------- Python --------
if (Get-Command python -ErrorAction SilentlyContinue) {
    Log "Python already installed. Skipping."
} else {
    Log "Installing Python..."

    winget install Python.Python.3.13 -e --source winget `
        --accept-package-agreements `
        --accept-source-agreements

    if ($LASTEXITCODE -eq 0) {
        Log "Python installed successfully."
    } else {
        Log "Failed to install Python"
        Log "Download manually: https://www.python.org/downloads/"
    }
}

# -------- fastfetch --------
if (Is-WingetInstalled "fastfetch-cli.fastfetch") {
    Log "fastfetch already installed. Skipping."
} else {
    Log "Installing fastfetch..."

    $output = winget install fastfetch --source winget `
        --accept-package-agreements `
        --accept-source-agreements 2>&1

    if ($LASTEXITCODE -eq 0 -or $output -match "No available upgrade found") {
        Log "fastfetch installed or already up to date."
    } else {
        Log "Failed to install fastfetch"
        Log "Download manually: https://github.com/fastfetch-cli/fastfetch"
    }
}

# -------- Windhawk --------
Log "Windhawk is not available via winget."
Log "Download manually: https://windhawk.net/ (MOST MODS ARE NOT COMPATIBLE WITH WINDOWS 10, ONLY FOR WINDOWS 11 USERS.)"

# -------- Core packages --------
$packages = @(
    @{ id="Microsoft.PowerShell"; name="PowerShell"; url="https://github.com/PowerShell/PowerShell" },
    @{ id="Microsoft.WindowsTerminal"; name="Windows Terminal"; url="https://aka.ms/terminal" },
    @{ id="Neovim.Neovim"; name="Neovim"; url="https://neovim.io/" },
    @{ id="DEVCOM.JetBrainsMonoNerdFont"; name="JetBrainsMono Nerd Font"; url="https://www.nerdfonts.com/" },
    @{ id="Flow-Launcher.Flow-Launcher"; name="Flow Launcher"; url="https://www.flowlauncher.com/" },
    @{ id="glzr-io.glazewm"; name="GlazeWM"; url="https://github.com/glzr-io/glazewm" },
    @{ id="AmN.yasb"; name="YASB"; url="https://github.com/amnweb/yasb" },
    @{ id="JanDeDobbeleer.OhMyPosh"; name="oh-my-posh"; url="https://ohmyposh.dev/" },
    @{ id="ImageMagick.ImageMagick"; name="ImageMagick"; url="https://imagemagick.org/" },
    @{ id="karlstav.cava"; name="cava"; url="https://github.com/karlstav/cava" }
)

foreach ($pkg in $packages) {
    Install-Winget $pkg.id $pkg.name $pkg.url
}

# ==========================================
# PYTHON + PIP
# ==========================================

function Test-Pip {
    try {
        python -m pip --version | Out-Null
        return $true
    } catch {
        return $false
    }
}

if (-not (Test-Pip)) {
    Log "pip missing. Attempting ensurepip..."
    python -m ensurepip --upgrade
}

if (-not (Test-Pip)) {
    Log "pip still unavailable. Aborting pip installs."
} else {
    Log "pip ready."

    Log "Upgrading pip..."
    python -m pip install --upgrade pip

    Log "Installing Python packages..."
    python -m pip install pywal16 colorthief colorz haishoku

    if ($LASTEXITCODE -eq 0) {
        Log "Python packages installed successfully."
    } else {
        Log "Some Python packages failed to install."
    }
}

# -------- Winwal --------
$winwalDir = "$env:USERPROFILE\winwal"

if (Test-Path $winwalDir) {
    Log "Winwal already exists at $winwalDir. Skipping clone."
} else {
    Log "Preparing Winwal installation..."

    # Ensure Git is available
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Log "Git is not installed. Installing Git..."

        winget install --id Git.Git -e --source winget `
            --accept-package-agreements `
            --accept-source-agreements

        if ($LASTEXITCODE -ne 0) {
            Log "Failed to install Git. Cannot clone Winwal."
            return
        }
    } else {
        Log "Git already installed."
    }

    Log "Cloning Winwal repository..."

    $output = git clone https://github.com/scaryrawr/winwal.git $winwalDir 2>&1

    if ($LASTEXITCODE -eq 0) {
        Log "Winwal cloned successfully."
    } else {
        Log "Failed to clone Winwal."
        Log $output
    }
}

# ==========================================
# FINISH
# ==========================================

Log "Setup complete!"
Log "Log file saved to: $LogFile"

Write-Host ""
Read-Host "Press ENTER to exit..."