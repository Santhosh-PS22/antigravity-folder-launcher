# Antigravity IDE Folder Shortcut (`ag .`)

A lightweight Windows command-line launcher to open the current folder directly in Google Antigravity IDE, similar to VS Code's `code .` command.

Works in **File Explorer's address bar (`Alt + D`)**, **Command Prompt**, **PowerShell**, **Windows Terminal**, and **Run (`Win + R`)**.

No custom `.exe` to download, no compiler needed, and no administrator rights required.

---

## Why No Custom `.exe` Is Needed

When we first looked into this, we considered compiling a small C# `ag.exe` wrapper to forward `ag .` from File Explorer. Checking how VS Code itself implements `code .` on Windows revealed a cleaner built-in solution:

| Where you type `ag .` | What Windows runs | Why it works |
| --- | --- | --- |
| **File Explorer (`Alt + D`)** & **Run (`Win + R`)** | `Antigravity IDE.exe` (via `HKCU\...\App Paths\ag.exe`) | Matches VS Code's exact `code.exe` registration — no console flash, no wrapper binary, and handles spaces/flags natively. |
| **CMD, PowerShell & Windows Terminal** | `bin\ag.cmd` → `bin\antigravity-ide.cmd` | Forwards all arguments and keeps CLI flags like `ag --version` and `ag --help` working with terminal output. |

Because there is no unsigned `.exe` in this repository, users avoid Windows SmartScreen warnings and antivirus false positives while getting a true one-click setup.

---

## Quick Start

### Option 1: Double-click installer (easiest)

1. Download or clone this repository.
2. Double-click **`install.cmd`**.
3. Wait for the `[OK]` confirmation lines, then press any key to close the window.

No admin prompt is required — everything is configured for your Windows user account (`HKCU`).

### Option 2: Run from PowerShell

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
```

Want a different shortcut name (for example, `agy` instead of `ag`)?

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -CommandName agy
```

Installed Antigravity IDE in a custom folder?

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1 -InstallDir "D:\Apps\Antigravity IDE"
```

---

## How to Use

- **File Explorer:** Open any folder, press `Alt + D`, type `ag .`, and press `Enter`.
- **Command Prompt / PowerShell / Terminal:** Inside any folder, run:
  ```cmd
  ag .
  ```
- **Specific folder or file:**
  ```cmd
  ag "C:\path\to\my project"
  ag README.md
  ```
- **CLI flags (in terminals):**
  ```cmd
  ag --version
  ag --help
  ```
- **Windows Run (`Win + R`):**
  ```text
  ag C:\path\to\folder
  ```

---

## What `install.cmd` / `install.ps1` Does

1. Automatically locates your **Antigravity IDE** installation (per-user `%LOCALAPPDATA%\Programs\Antigravity IDE`, `%ProgramFiles%\Antigravity IDE`, `%ProgramFiles(x86)%\Antigravity IDE`, or via `antigravity-ide.cmd` on `PATH`).
2. Checks if another unrelated `ag` command already exists on your `PATH` and warns you if so.
3. Creates `bin\ag.cmd` forwarding all arguments to `bin\antigravity-ide.cmd`.
4. Adds Antigravity IDE's `bin` folder to your **User `PATH`** (only if it is not already there).
5. Registers `HKCU\Software\Microsoft\Windows\CurrentVersion\App Paths\ag.exe` pointing directly to `Antigravity IDE.exe`.

---

## Uninstall

Double-click **`uninstall.cmd`**, or run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
```

If you installed with a custom name:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1 -CommandName agy
```

The uninstaller only removes the registry key if it points to Antigravity IDE, and only removes `bin\<name>.cmd` if it wraps `antigravity-ide.cmd`. It leaves Antigravity's `bin` folder on your `PATH` so `antigravity-ide` keeps working.

---

## Manual Setup (No Script)

If you prefer to configure everything yourself in Command Prompt:

1. Create a file named `ag.cmd` inside `%LOCALAPPDATA%\Programs\Antigravity IDE\bin\` with these lines:
   ```bat
   @echo off
   REM antigravity-folder-launcher
   call "%~dp0antigravity-ide.cmd" %*
   ```
2. Make sure `%LOCALAPPDATA%\Programs\Antigravity IDE\bin` is listed in your Windows **User `PATH`**.
3. Register the File Explorer App Path (run in Command Prompt):
   ```cmd
   reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\App Paths\ag.exe" /ve /t REG_SZ /d "%LOCALAPPDATA%\Programs\Antigravity IDE\Antigravity IDE.exe" /f
   ```
4. Open a new terminal window and try `ag .`.

To remove manually:

```cmd
del "%LOCALAPPDATA%\Programs\Antigravity IDE\bin\ag.cmd"
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\App Paths\ag.exe" /f
```

---

## Troubleshooting

- **`ag` opens another tool (like The Silver Searcher):** Another `ag` program is already on your `PATH`. Re-run the installer with `-CommandName agy` (or another short name you like).
- **`ag` is not recognized in an already-open terminal:** Close and reopen your terminal window so it picks up the updated User `PATH`.
- **An older custom `ag.exe` is in Antigravity's `bin` folder:** The installer warns you if it sees one, because Windows runs `.exe` before `.cmd` in terminals. Removing that custom `ag.exe` lets `ag.cmd` handle CLI flags like `ag --version` properly.
- **File Explorer opens a web search instead of Antigravity:** Re-run `install.cmd` and verify `HKCU\Software\Microsoft\Windows\CurrentVersion\App Paths\ag.exe` points to your actual `Antigravity IDE.exe` path.

---

## Background

For the step-by-step discovery log (from testing `antigravity-ide.cmd`, `ag.cmd`, `cmd /c ag .`, and the earlier C# `ag.exe` experiment to finding the direct `App Paths` method), see [antigravity-folder-launcher-summary.txt](./antigravity-folder-launcher-summary.txt).

## Requirements

- Windows 10 or Windows 11
- Google Antigravity IDE installed (tested with Antigravity IDE `1.107.0` on Windows 11)

## Author

- **Name:** Santhosh Panneer Selvam
- **Portfolio:** https://santhosh-ps22.github.io/portfolio/
- **Email:** `santhoshpanneer03@gmail.com`
- **LinkedIn:** https://www.linkedin.com/in/santhosh-panneer-selvam-547721358/

## License

This project is open source under the [MIT License](./LICENSE).
