# Windows Setup Automation Script

A comprehensive PowerShell script to automate the setup of a Windows development environment. It installs essential software, CLI tools, developer stacks (Java/GraalVM), and configures a productive terminal experience.

## 🚀 Overview

This script uses [WinGet](https://github.com/microsoft/winget-cli) and [Scoop](https://scoop.sh/) to manage packages. It's designed to be modular, allowing you to choose which components to install.

### Key Features:
- **Interactive & Auto Mode**: Run step-by-step or fully automated.
- **Package Management**: Leverages both WinGet (for native apps) and Scoop (for CLI tools).
- **Developer Stack**: Installs JDKs (Oracle & GraalVM), Maven, and MSVC Build Tools.
- **Terminal Enhancements**: Configures PowerShell 7 with Oh My Posh, FZF, Zoxide, and custom aliases.
- **Yazi File Manager**: Full setup including configuration and environment variables for seamless navigation.

## 📦 What's Included?

### 1. Native Applications (via WinGet)
- **PowerShell 7**: Modern terminal experience.
- **JetBrains IntelliJ IDEA Ultimate**: Leading Java IDE.
- **DBeaver Community**: Database management tool.
- **RedHat Podman & Docker Compose**: Containerization without Docker Desktop.
- **AWS CLI**: Cloud management.
- **Greenshot**: Screenshot utility.
- **Firefox & Notepad++**: Essential productivity tools.

### 2. CLI Tools & Dev Stack (via Scoop)
- **Java**: Oracle JDK LTS, GraalVM Oracle 21 JDK.
- **Utilities**: `fzf` (fuzzy finder), `jq` (JSON processor), `zoxide` (smarter cd), `gsudo` (sudo for Windows).
- **File Management**: `yazi` (terminal file manager), `7zip`, `ffmpeg`.
- **Terminal**: `wezterm` (highly configurable terminal emulator), `oh-my-posh` (prompt theme), `JetBrainsMono Nerd Font`.

### 3. System Configuration
- **MSVC Build Tools**: Required for GraalVM Native Image compilation.
- **PowerShell Profile**: Sets up aliases, theme initialization, and Emacs-style keybindings.

## 🛠 Usage

### Prerequisites
- Windows 10/11.
- PowerShell execution policy must allow script execution:
  ```powershell
  Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
  ```

### Running the Script
1. Clone this repository or download `setup.ps1`.
2. Open a terminal and navigate to the script directory.
3. Execute the script: `.\src\setup.ps1`

## ⌨️ How to Use Installed Tools

### ☕ Managing Java Versions
Since Java is installed via Scoop, you can easily switch between versions:
- **List installed versions**: `scoop list`
- **Switch version**: `scoop reset oraclejdk-lts` or `scoop reset graalvm-oracle-21jdk`
- **Check current version**: `java -version`

### 📂 Yazi (Terminal File Manager)
The script installs a custom wrapper `y` to sync the terminal directory with Yazi:
- **Launch**: Type `y` in your terminal.
- **Navigation**: Use arrow keys or `hjkl`.
- **Quit & Sync CWD**: Press `q`. The terminal will stay in the directory you were browsing in Yazi.
- **Preview**: Integrated with WezTerm for image/file previews.

### 🔍 Terminal Productivity
- **Zoxide (Smart CD)**: Use `z <directory_name>` to jump to frequently visited folders (e.g., `z proj` instead of `cd D:\Projects\MyProject`).
- **FZF (Fuzzy Finder)**: 
  - `Ctrl+T`: Search files in current dir.
  - `Ctrl+R`: Search command history.
  - Custom Aliases: `fnpp` (search file and open in Notepad++) and `fvim` (search and open in Vim).
- **Aliases**:
  - `idea`: Launch IntelliJ IDEA.
  - `npp`: Launch Notepad++.
  - `ggdw`: Go to Downloads folder.
  - `ggpr`: Go to Projects folder (`D:\Projects`).

## ⚙️ Customization
Modify `$apps` and `$devTools` arrays in `setup.ps1` to add or remove software.

## ⚠️ Notes
- **Restart Required**: Restart your terminal after installation for all changes to take effect.
- **MSVC Environment**: The script automatically configures MSVC environment variables in your PowerShell profile to support GraalVM Native Image out of the box.

---
*Created for personal workflow automation.*
