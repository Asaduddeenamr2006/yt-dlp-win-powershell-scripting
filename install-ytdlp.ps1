# ==============================================================================
# yt-dlp Auto-Installer for Windows
# Based on: https://github.com/yt-dlp/yt-dlp#installation
# Follows: Microsoft winget best practices + SHA256 verification
# ==============================================================================

#Requires -RunAsAdministrator

param(
    [switch]$Force,
    [switch]$SkipFFmpeg
)

# ----------------------------- Configuration ----------------------------------
$ErrorActionPreference = 'Stop'
$InstallDir = "$env:LOCALAPPDATA\yt-dlp"
$GitHubRepo = "yt-dlp/yt-dlp"
$FFmpegRepo = "GyanD/codexffmpeg"

# ----------------------------- Colors -----------------------------------------
function Write-Info  { param($Msg) Write-Host "[INFO]  " -NoNewline -ForegroundColor Green;  Write-Host $Msg }
function Write-Warn  { param($Msg) Write-Host "[WARN]  " -NoNewline -ForegroundColor Yellow; Write-Host $Msg }
function Write-Err   { param($Msg) Write-Host "[ERROR] " -NoNewline -ForegroundColor Red;    Write-Host $Msg }
function Write-Ok    { param($Msg) Write-Host "[OK]    " -NoNewline -ForegroundColor Cyan;   Write-Host $Msg }

# ----------------------------- Check Existing ---------------------------------
function Test-Command {
    param([string]$Name)
    $null -ne (Get-Command $Name -ErrorAction SilentlyContinue)
}

# ----------------------------- GitHub Release Helper --------------------------
function Get-LatestRelease {
    param([string]$Repo, [string]$AssetPattern)
    
    $apiUrl = "https://api.github.com/repos/$Repo/releases/latest"
    Write-Info "Fetching latest release from $Repo..."
    
    try {
        $release = Invoke-RestMethod -Uri $apiUrl -Headers @{ "User-Agent" = "PowerShell" }
        $asset = $release.assets | Where-Object { $_.name -match $AssetPattern } | Select-Object -First 1
        
        if (-not $asset) {
            throw "Asset matching '$AssetPattern' not found"
        }
        
        return @{
            Version = $release.tag_name
            Name    = $asset.name
            Url     = $asset.browser_download_url
            SHA256  = ($release.assets | Where-Object { $_.name -eq "$($asset.name).sha256" }).browser_download_url
        }
    }
    catch {
        Write-Err "Failed to fetch release: $_"
        exit 1
    }
}

# ----------------------------- SHA256 Verification ----------------------------
function Verify-SHA256 {
    param([string]$File, [string]$ExpectedHash)
    
    if (-not $ExpectedHash) {
        Write-Warn "No SHA256 available, skipping verification"
        return $true
    }
    
    Write-Info "Verifying SHA256..."
    $actual = (Get-FileHash -Path $File -Algorithm SHA256).Hash
    
    if ($actual -eq $ExpectedHash.ToUpper()) {
        Write-Ok "SHA256 verified ✓"
        return $true
    }
    else {
        Write-Err "SHA256 mismatch!"
        Write-Err "Expected: $ExpectedHash"
        Write-Err "Actual:   $actual"
        return $false
    }
}

# ----------------------------- Install yt-dlp ---------------------------------
function Install-YtDlp {
    if ((Test-Command 'yt-dlp') -and -not $Force) {
        $ver = (yt-dlp --version)
        Write-Ok "yt-dlp already installed (version $ver)"
        return
    }
    
    Write-Info "Installing yt-dlp..."
    
    # Method 1: Try winget (recommended by official docs)
    if (Test-Command 'winget') {
        Write-Info "Using winget (official method)..."
        winget install --id yt-dlp.yt-dlp --accept-source-agreements --accept-package-agreements --silent
        if ($LASTEXITCODE -eq 0) {
            Write-Ok "yt-dlp installed via winget ✓"
            return
        }
        Write-Warn "winget failed, falling back to direct download..."
    }
    
    # Method 2: Direct download from GitHub releases (fallback)
    $release = Get-LatestRelease -Repo $GitHubRepo -AssetPattern 'yt-dlp\.exe$'
    
    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    $zipPath = "$env:TEMP\$($release.Name)"
    
    Write-Info "Downloading $($release.Version)..."
    Invoke-WebRequest -Uri $release.Url -OutFile $zipPath -UseBasicParsing
    
    # Verify SHA256
    $shaRelease = Get-LatestRelease -Repo $GitHubRepo -AssetPattern 'SHA2-256SUMS'
    if ($shaRelease.Url) {
        $sumsPath = "$env:TEMP\SHA2-256SUMS"
        Invoke-WebRequest -Uri $shaRelease.Url -OutFile $sumsPath -UseBasicParsing
        $expectedHash = (Get-Content $sumsPath | Select-String $release.Name).ToString().Split(' ')[0]
        if (-not (Verify-SHA256 -File $zipPath -ExpectedHash $expectedHash)) {
            Remove-Item $zipPath -Force
            exit 1
        }
    }
    
    $destPath = "$InstallDir\yt-dlp.exe"
    Move-Item -Path $zipPath -Destination $destPath -Force
    Write-Ok "yt-dlp downloaded to $destPath"
    
    # Add to PATH if not already there
    $currentPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if ($currentPath -notlike "*$InstallDir*") {
        [Environment]::SetEnvironmentVariable('Path', "$currentPath;$InstallDir", 'User')
        $env:Path += ";$InstallDir"
        Write-Ok "Added $InstallDir to PATH"
    }
}

# ----------------------------- Install FFmpeg ---------------------------------
function Install-FFmpeg {
    if ($SkipFFmpeg) {
        Write-Warn "Skipping FFmpeg installation"
        return
    }
    
    if ((Test-Command 'ffmpeg') -and -not $Force) {
        Write-Ok "ffmpeg already installed"
        return
    }
    
    Write-Info "Installing ffmpeg..."
    
    if (Test-Command 'winget') {
        winget install --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements --silent
        if ($LASTEXITCODE -eq 0) {
            Write-Ok "ffmpeg installed via winget ✓"
            return
        }
    }
    
    Write-Warn "winget failed for ffmpeg. Please install manually:"
    Write-Host "  winget install Gyan.FFmpeg" -ForegroundColor Cyan
    Write-Host "  or download from: https://www.gyan.dev/ffmpeg/builds/" -ForegroundColor Cyan
}

# ----------------------------- Main -------------------------------------------
function Main {
    Write-Host ""
    Write-Host "╔════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║   yt-dlp Installer for Windows         ║" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════╝" -ForegroundColor Cyan
    Write-Host ""
    
    Install-YtDlp
    Install-FFmpeg
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
    Write-Ok "Installation complete!"
    Write-Host ""
    Write-Host "Verify with:" -ForegroundColor Yellow
    Write-Host "  yt-dlp --version" -ForegroundColor Cyan
    Write-Host "  ffmpeg -version" -ForegroundColor Cyan
    Write-Host ""
    Write-Warn "Restart PowerShell if commands not found"
}

Main