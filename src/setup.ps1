# --- Global Automation Flag ---
$AutoConfirm = $false
Write-Host "===============================================" -ForegroundColor Cyan
$mode = Read-Host "Run in FULL AUTO mode (Answer YES to everything)? [y/N]"
if ($mode -eq "y" -or $mode -eq "Y") {
    $AutoConfirm = $true
    Write-Host ">>> Full Auto Mode: ENABLED" -ForegroundColor Green
}
Write-Host "===============================================" -ForegroundColor Cyan

# --- Helper Function for Interactive Prompts ---
function Confirm-Step {
    param([string]$StepName)

    if ($AutoConfirm) {
        Write-Host ""
        Write-Host ">>> AUTO-EXECUTING: $StepName" -ForegroundColor DarkCyan
        return $true
    }

    Write-Host ""
    Write-Host ">>> STEP: $StepName" -ForegroundColor Yellow
    $choice = Read-Host "Proceed? [Y/n]"
    if ($choice -eq "" -or $choice -eq "y" -or $choice -eq "Y") { return $true }
    return $false
}

# 1. Update WinGet Index
if (Confirm-Step "Update WinGet Source Index") {
    Write-Host "--- Updating WinGet Source Index ---" -ForegroundColor Cyan
    winget source update
}

# 2. Main Software (Native Apps)
if (Confirm-Step "Install Main Software (IntelliJ, DBeaver, Podman, AWS, Greenshot)") {
    $apps = @(
        "Microsoft.PowerShell",             # PowerShell 7
        "JetBrains.IntelliJIDEA.Ultimate",
        "Notepad++.Notepad++",
        "DBeaver.DBeaver.Community",
        "Mozilla.Firefox",
        "RedHat.Podman",
        "Docker.DockerCompose",             # Compose support for Podman
        "Amazon.AWSCLI",                    # AWS Command Line Interface
        "Greenshot.Greenshot"               # Screenshot tool
    )

    foreach ($app in $apps) {
        Write-Host "Checking Package: $app" -ForegroundColor Cyan
        winget install --id $app --silent --accept-package-agreements --accept-source-agreements
    }
}

# 3. Setup Scoop & Buckets
if (Confirm-Step "Install Scoop and configure Buckets") {
    if (!(Get-Command scoop -ErrorAction SilentlyContinue)) {
        Write-Host "--- Installing Scoop ---" -ForegroundColor Cyan
        Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
    }

    Write-Host "--- Configuring Scoop & Git ---" -ForegroundColor Cyan
    scoop install git
    git config --global credential.helper manager

    if (!(scoop bucket list | Select-String "java")) { scoop bucket add java }
    if (!(scoop bucket list | Select-String "extras")) { scoop bucket add extras }
    if (!(scoop bucket list | Select-String "nerdfonts")) { scoop bucket add nerdfonts https://github.com/matthewjberger/scoop-nerd-fonts.git }
    scoop update

    # --- Critical for YAZI ---
    # Use file.exe from Git
    $gitFileExe = "$env:USERPROFILE\scoop\apps\git\current\usr\bin\file.exe"
    Write-Host "--- Setting up YAZI_FILE_ONE Environment Variable ---" -ForegroundColor Cyan
    [Environment]::SetEnvironmentVariable("YAZI_FILE_ONE", $gitFileExe, "User")
    $env:YAZI_FILE_ONE = $gitFileExe
}

# 4. Java Stack, Yazi & CLI Utils
if (Confirm-Step "Install Java Stack, Yazi and CLI Tools") {
    $devTools = @(
        "oraclejdk-lts",
        "graalvm-oracle-21jdk",
        "maven",
        "fzf",
        "oh-my-posh",
        "JetBrainsMono-NF",
        "jq",
        "gsudo",
        "yazi",
        "zoxide",
        "ffmpeg",
        "7zip",
        "poppler",
        "wezterm"
    )

    foreach ($tool in $devTools) {
        Write-Host "Scoop Installing: $tool" -ForegroundColor Cyan
        scoop install $tool
    }
}

# 5. MSVC for GraalVM Native Image
if (Confirm-Step "Install MSVC Build Tools (Required for Native Image)") {
    Write-Host "--- Installing MSVC Build Tools ---" -ForegroundColor Cyan
    winget install --id Microsoft.VisualStudio.2022.BuildTools --override "--quiet --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
}

# 6. PowerShell Profile Configuration
if (Confirm-Step "Configure PowerShell 7 Profile (Yazi, Aliases, Theme)") {
    Write-Host "--- Merging and Creating PowerShell Profile ---" -ForegroundColor Cyan

    $profileContent = @'
# =====================================================================
# 0. KEYBOARD SETTINGS (PSReadLine)
# =====================================================================
Set-PSReadLineOption -EditMode Emacs
Set-PSReadLineKeyHandler -Chord "Ctrl-v" -Function Paste

# =====================================================================
# 1. INITIALIZATION & THEME
# =====================================================================
# Oh My Posh Theme
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH\amro.omp.json" | Invoke-Expression
}

# fzf configuration
if (Get-Module -ListAvailable -Name PsFzf) {
    Import-Module PsFzf
    Set-PsFzfOption -TabExpansion -GitKeyBindings -EnableAliasFuzzyHistory
}
$env:FZF_DEFAULT_OPTS = "--multi --bind 'ctrl-a:select-all,ctrl-r:deselect-all,tab:toggle+down,shift-tab:toggle+up'"

# Zoxide (Smart CD)
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    zoxide init powershell | Out-String | Invoke-Expression
}

# =====================================================================
# 2. CUSTOM FUNCTIONS & NAVIGATION
# =====================================================================
function ggdw { cd ~\Downloads }
function ggpr { cd D:\Projects }
function fnpp { npp (fzf) }
function fvim { vim (fzf) }

# Yazi wrapper for seamless CWD switching
function y {
    $tmp = New-TemporaryFile
    yazi --cwd-file="$tmp" $args
    if (Test-Path $tmp) {
       $cwd = Get-Content $tmp
       if ($cwd -and $cwd -ne $PWD) { cd "$cwd" }
       Remove-Item $tmp
    }
}

function Open-InNotepadPlusPlus {
    param([string]$Path)
    if ($Path) { & "C:\Program Files\Notepad++\notepad++.exe" $Path }
    else { & "C:\Program Files\Notepad++\notepad++.exe" }
}

# =====================================================================
# 3. ALIASES & ENV TOOLS
# =====================================================================
Set-Alias npp Open-InNotepadPlusPlus
Set-Alias idea "idea64.exe"

# GraalVM / MSVC Environment Automator
if (!(Test-Path env:VCINSTALLDIR)) {
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (Test-Path $vswhere) {
        $vsPath = & $vswhere -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
        if ($vsPath) {
            $devCmd = Join-Path $vsPath "Common7\Tools\VsDevCmd.bat"
            if (Test-Path $devCmd) {
                cmd /c " `"$devCmd`" -arch=x64 & set " | Foreach-Object {
                    if ($_ -match "^(.*?)=(.*)$") { Set-Content "env:$($matches[1])" $matches[2] }
                }
            }
        }
    }
}
'@

    $profileDir = Split-Path $PROFILE
    if (!(Test-Path $profileDir)) { New-Item -Path $profileDir -ItemType Directory -Force }
    Set-Content -Path $PROFILE -Value $profileContent -Encoding UTF8
    Write-Host "Profile created successfully!" -ForegroundColor Green
}

# 7. Yazi Configuration (KILL FILE.EXE PROCESSES)
if (Confirm-Step "Configure Yazi") {
    Write-Host "--- Configuring Yazi Settings (No-File Mode) ---" -ForegroundColor Cyan

    $yaziConfigDir = "$env:APPDATA\yazi\config"
    if (!(Test-Path $yaziConfigDir)) {
        New-Item -Path $yaziConfigDir -ItemType Directory -Force | Out-Null
    }

    $yaziToml = @"
[manager]
ratio          = [ 1, 3, 4 ]
sort_by        = "alphabetical"
show_hidden    = true
image_preview_method = "wezterm"

[preview]
image_filter    = "triangle"
image_quality   = 75
max_width       = 1500
max_height      = 1500

[opener]
edit = [
    { run = 'npp "%*"', block = true, desc = "Notepad++" },
]
"@

    Set-Content -Path "$yaziConfigDir\yazi.toml" -Value $yaziToml -Encoding UTF8
    Write-Host "Yazi configured! Previews enabled via WezTerm." -ForegroundColor Green
}

Write-Host "`n✅ SETUP PROCESS FINISHED!" -ForegroundColor Green
Write-Host "!!! PLEASE RESTART YOUR TERMINAL FOR CHANGES TO TAKE EFFECT !!!" -ForegroundColor Yellow
