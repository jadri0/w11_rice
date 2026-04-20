# =========================
# VARIABLES
# =========================
$walCachePath = "$HOME\.cache\wal\colors.json"
$configPath   = "$HOME\.glzr\glazewm\config.yaml"

# =========================
# LOAD COLORS
# =========================
$walColors = Get-Content $walCachePath | ConvertFrom-Json

$focusedColor   = $walColors.colors.color4
$unfocusedColor = $walColors.colors.color8

Write-Host "Focused: $focusedColor"
Write-Host "Unfocused: $unfocusedColor"

# =========================
# LOAD CONFIG
# =========================
$config = Get-Content $configPath -Raw

# =========================
# REPLACE COLORS (DIRECT)
# =========================

# focused window border color
$config = $config -replace "focused_window:(.|\n)*?color:\s*'#?[0-9a-fA-F]+'", 
    "focused_window:`n    border:`n      enabled: true`n      color: '$focusedColor'"

# other windows border color
$config = $config -replace "other_windows:(.|\n)*?color:\s*'#?[0-9a-fA-F]+'", 
    "other_windows:`n    border:`n      enabled: true`n      color: '$unfocusedColor'"

# =========================
# SAVE
# =========================
Set-Content $configPath $config

# =========================
# RELOAD GLAZEWM
# =========================
glazewm command wm-reload-config