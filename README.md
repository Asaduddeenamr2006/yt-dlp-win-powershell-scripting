# 📄 README.md

```markdown
<div align="center">

# 🎬 YT-DLP PowerShell Toolkit

### A modern PowerShell toolkit for downloading videos and audio from YouTube and 1000+ sites

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue?logo=powershell)](https://github.com/PowerShell/PowerShell)
[![yt-dlp](https://img.shields.io/badge/yt--dp-latest-red?logo=youtube)](https://github.com/yt-dlp/yt-dlp)
[![Windows](https://img.shields.io/badge/Windows-10%2F11-0078D6?logo=windows)](https://www.microsoft.com/windows)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](http://makeapullrequest.com)

[Installation](#-installation) •
[Usage](#-usage) •
[Features](#-features) •
[Screenshots](#-screenshots) •
[Requirements](#-requirements) •
[Contributing](#-contributing)

</div>

---

## 📖 Overview

A collection of **two PowerShell scripts** that provide a complete solution for media downloading on Windows:

1. **`install-ytdlp.ps1`** — One-command installer for `yt-dlp` and `ffmpeg`
2. **`yt-dl.ps1`** — Interactive downloader with quality selection

Built following best practices from popular GitHub projects like [`yt-dlp`](https://github.com/yt-dlp/yt-dlp), [`spotDL`](https://github.com/spotDL/spotify-downloader), and [`gallery-dl`](https://github.com/mikf/gallery-dl).

> 💡 **Philosophy:** "Don't reinvent the wheel" — we use `winget`, GitHub APIs, and standard patterns instead of building from scratch.

---

## 📦 Scripts

### 1. `install-ytdlp.ps1` — Auto Installer

Automatically installs `yt-dlp` and `ffmpeg` using the **official recommended methods**.

**Features:**
- ✅ Uses `winget` first (Microsoft's official package manager)
- ✅ Fallback to direct GitHub releases download
- ✅ SHA256 verification for security
- ✅ Idempotent (won't reinstall if already exists)
- ✅ Auto PATH configuration
- ✅ Supports `-Force` and `-SkipFFmpeg` parameters

### 2. `yt-dl.ps1` — Interactive Downloader

A user-friendly CLI tool for downloading videos and audio.

**Features:**
- 🔄 Infinite loop (never closes after download)
- 📹 5 video quality options (360p → 4K/8K)
- 🎵 4 audio formats (MP3 128/192/320, M4A)
- ✅ URL validation before download
- 📂 Auto-organized folders (`videos/` and `music/`)
- 📝 Download history log
- 🎨 Colored output
- 🖼️ Auto-embed thumbnail + metadata
- 🌐 Supports 1000+ sites (YouTube, SoundCloud, Twitter, TikTok, Instagram...)

---

## 🚀 Installation

### Step 1: Install Dependencies

Open PowerShell and run:

```powershell
# Download the installer
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/YOUR_USERNAME/yt-dlp-toolkit/main/install-ytdlp.ps1" -OutFile "install-ytdlp.ps1"

# Run it
.\install-ytdlp.ps1
```

Or manually:

```powershell
winget install yt-dlp.yt-dlp Gyan.FFmpeg
```

### Step 2: Download the Downloader Script

```powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/YOUR_USERNAME/yt-dlp-toolkit/main/yt-dl.ps1" -OutFile "yt-dl.ps1"
```

### Step 3: (Optional) Create a Shortcut

Create `yt-dl.bat` for double-click execution:

```batch
@echo off
powershell -ExecutionPolicy Bypass -File "%~dp0yt-dl.ps1"
pause
```

---

## 💻 Usage

### Installer Options

```powershell
# Basic installation
.\install-ytdlp.ps1

# Force reinstall
.\install-ytdlp.ps1 -Force

# Skip ffmpeg (if already installed)
.\install-ytdlp.ps1 -SkipFFmpeg
```

### Downloader Usage

```powershell
# Run the interactive downloader
.\yt-dl.ps1
```

**Workflow:**

1. **Paste URL** → YouTube, SoundCloud, Twitter, TikTok, Instagram, etc.
2. **Choose type** → Video or Audio
3. **Select quality** → From 360p to 4K, or MP3 128-320kbps
4. **Download** → Files saved to `~/Downloads/yt-downloads/`
5. **Repeat** → Script loops back for next download

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 🔄 **Infinite Loop** | Never closes after download, ready for next |
| 📹 **Video Quality** | 5 options: 360p, 480p, 720p, 1080p, Best |
| 🎵 **Audio Quality** | MP3 (128/192/320 kbps) or M4A |
| ✅ **URL Validation** | Checks URL before downloading |
| 📂 **Auto Organization** | Separate `videos/` and `music/` folders |
| 📝 **History Log** | Tracks all downloads in `history.log` |
| 🎨 **Colored Output** | Green INFO, Yellow WARN, Red ERROR |
| 🖼️ **Metadata Embed** | Auto-embeds thumbnail + metadata |
| 🌐 **Multi-Site** | 1000+ sites supported via yt-dlp |
| 🔍 **Dependency Check** | Verifies yt-dlp and ffmpeg installed |

---

## 📸 Screenshots

### Installer

```
╔════════════════════════════════════════╗
║   yt-dlp Installer for Windows         ║
╚════════════════════════════════════════╝

[INFO]  Installing yt-dlp...
[INFO]  Using winget (official method)...
[OK]    yt-dlp installed via winget ✓
[INFO]  Installing ffmpeg...
[OK]    ffmpeg installed via winget ✓

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[OK]    Installation complete!

Verify with:
  yt-dlp --version
  ffmpeg -version
```

### Downloader

```
   __  ______   __  __   ____  __ __   ____   _____
  / / / / __/  / / / /  / __ \/_  _/  / __ \ / ___/
 / / / / /___ / /_/ /  / / / / / /   / / / // /__
/_/_/ /_____//_____/  /_/ /_/ /_/   /_/ /_/ \___/

  Version: 1.0.0 | Downloads: C:\Users\You\Downloads\yt-downloads
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Paste URL YouTube, SoundCloud, Twitter, etc:
> https://www.youtube.com/watch?v=dQw4g9WgXcQ

[INFO]  Validating URL...

What do you want to download?
  1 - Video
  2 - Audio MP3/M4A
  3 - Get video info only
  0 - New URL

Choice: 1

Select Video Quality:
  1 - Best available up to 4K/8K
  2 - 1080p Full HD
  3 - 720p HD
  4 - 480p SD
  5 - 360p Low
  0 - Back to main menu

Choice 1-5: 2

[INFO]  Starting video download...
[INFO]  Video saved to: C:\Users\You\Downloads\yt-downloads\videos\
```

---

## 📁 File Structure

```
yt-dlp-toolkit/
├── install-ytdlp.ps1      # Auto-installer script
├── yt-dl.ps1              # Interactive downloader
├── yt-dl.bat              # Quick-launch batch file (optional)
├── README.md              # This file
└── Downloads/
    └── yt-downloads/
        ├── videos/        # Downloaded videos
        ├── music/         # Extracted audio
        └── history.log    # Download history
```

---

## 🔧 Requirements

| Requirement | Version | Notes |
|-------------|---------|-------|
| **Windows** | 10/11 | PowerShell 5.1+ included |
| **PowerShell** | 5.1+ | Pre-installed on Windows |
| **yt-dlp** | Latest | Auto-installed by script |
| **ffmpeg** | Latest | Required for merging video+audio |
| **Internet** | Required | For downloading |

### Execution Policy

If you get an execution policy error, run once:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

---

## 🛠️ Configuration

Edit the top of `yt-dl.ps1` to customize:

```powershell
# Change download location
$DownloadDir = "$env:USERPROFILE\Downloads\yt-downloads"

# Change log file location
$LogFile = "$DownloadDir\history.log"
```

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Development Guidelines

- Follow PowerShell best practices ([PowerShell Best Practices](https://github.com/PoshCode/PowerShellPracticeAndStyle))
- Use meaningful variable names
- Add comments for complex logic
- Test on Windows 10/11
- Follow the "Don't reinvent the wheel" principle

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Credits

- **[yt-dlp](https://github.com/yt-dlp/yt-dlp)** — The core download engine
- **[FFmpeg](https://ffmpeg.org/)** — Audio/video processing
- **[Microsoft](https://www.microsoft.com/)** — PowerShell and winget
- **[GyanDev](https://www.gyan.dev/ffmpeg/builds/)** — FFmpeg Windows builds

---

## 🐛 Troubleshooting

### "yt-dlp is not recognized"

```powershell
# Restart PowerShell, or:
$env:Path += ";$env:LOCALAPPDATA\yt-dlp"
```

### "Execution policy error"

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### "ffmpeg not found"

```powershell
winget install Gyan.FFmpeg
```

### "URL validation failed"

- Check if the URL is correct
- Some videos may be age-restricted or region-locked
- Try updating yt-dlp: `yt-dlp -U`

---

## 📊 Supported Sites

yt-dlp supports **1000+ sites** including:

- YouTube
- SoundCloud
- Twitter/X
- TikTok
- Instagram
- Facebook
- Vimeo
- Dailymotion
- Twitch
- Reddit
- And many more...

Full list: [yt-dlp supported sites](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md)

---

## 🔗 Links

- **yt-dlp Official:** https://github.com/yt-dlp/yt-dlp
- **FFmpeg Official:** https://ffmpeg.org/
- **PowerShell Docs:** https://docs.microsoft.com/powershell/
- **Report Issues:** https://github.com/YOUR_USERNAME/yt-dlp-toolkit/issues

---

<div align="center">

**Made with ❤️ for the Windows community**

⭐ Star this repo if you find it useful!

</div>
```

---
