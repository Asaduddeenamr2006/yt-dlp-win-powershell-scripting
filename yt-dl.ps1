# ==============================================================================
# YT-DLP Interactive Downloader for Windows PowerShell
# ==============================================================================

# ----------------------------- Configuration ----------------------------------
$Version = "1.0.0"
$DownloadDir = "$env:USERPROFILE\Downloads\yt-downloads"
$LogFile = "$DownloadDir\history.log"

# ----------------------------- Colors Setup -----------------------------------
$Colors = @{
    Red    = 'Red'
    Green  = 'Green'
    Yellow = 'Yellow'
    Blue   = 'Cyan'
    White  = 'White'
}

# ----------------------------- Utility Functions ------------------------------
function Write-Banner {
    Clear-Host
    Write-Host ""
    Write-Host "   __  ______   __  __   ____  __ __   ____   _____" -ForegroundColor Cyan
    Write-Host "  / / / / __/  / / / /  / __ \/_  _/  / __ \ / ___/" -ForegroundColor Cyan
    Write-Host " / / / / /___ / /_/ /  / / / / / /   / / / // /__  " -ForegroundColor Cyan
    Write-Host "/_/_/ /_____//_____/  /_/ /_/ /_/   /_/ /_/ \___/  " -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  Version: $Version | Downloads: $DownloadDir" -ForegroundColor Yellow
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
}

function Write-Log {
    param(
        [string]$Level,
        [string]$Message
    )
    
    $color = switch ($Level) {
        'INFO'  { $Colors.Green }
        'WARN'  { $Colors.Yellow }
        'ERROR' { $Colors.Red }
        default { $Colors.White }
    }
    
    Write-Host "[$Level] " -ForegroundColor $color -NoNewline
    Write-Host $Message
}

function Test-Dependencies {
    $missing = @()
    
    if (-not (Get-Command yt-dlp -ErrorAction SilentlyContinue)) {
        $missing += 'yt-dlp'
    }
    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
        $missing += 'ffmpeg'
    }
    
    if ($missing.Count -gt 0) {
        Write-Log 'ERROR' "Missing dependencies: $($missing -join ', ')"
        Write-Log 'INFO'  'Install with:'
        Write-Host "  winget install yt-dlp ffmpeg" -ForegroundColor Cyan
        Write-Host "  or: pip install -U yt-dlp" -ForegroundColor Cyan
        exit 1
    }
}

function Test-Url {
    param([string]$Url)
    
    if ($Url -notmatch '^https?://') {
        return $false
    }
    
    try {
        $null = yt-dlp --simulate --no-warnings $Url 2>&1
        return $true
    }
    catch {
        return $false
    }
}

# ----------------------------- Video Quality Menu -----------------------------
function Select-VideoQuality {
    Write-Host ""
    Write-Host "Select Video Quality:" -ForegroundColor White
    Write-Host "  1 - Best available up to 4K/8K" -ForegroundColor Cyan
    Write-Host "  2 - 1080p Full HD" -ForegroundColor Cyan
    Write-Host "  3 - 720p HD" -ForegroundColor Cyan
    Write-Host "  4 - 480p SD" -ForegroundColor Cyan
    Write-Host "  5 - 360p Low" -ForegroundColor Cyan
    Write-Host "  0 - Back to main menu" -ForegroundColor Cyan
    Write-Host ""
    
    $choice = Read-Host "Choice 1-5"
    
    switch ($choice) {
        '1' { return 'bestvideo+bestaudio/best' }
        '2' { return 'bestvideo[height<=1080]+bestaudio/best[height<=1080]' }
        '3' { return 'bestvideo[height<=720]+bestaudio/best[height<=720]' }
        '4' { return 'bestvideo[height<=480]+bestaudio/best[height<=480]' }
        '5' { return 'bestvideo[height<=360]+bestaudio/best[height<=360]' }
        '0' { return 'BACK' }
        default { return 'bestvideo+bestaudio/best' }
    }
}

# ----------------------------- Audio Quality Menu -----------------------------
function Select-AudioQuality {
    Write-Host ""
    Write-Host "Select Audio Format:" -ForegroundColor White
    Write-Host "  1 - MP3 320kbps High Quality" -ForegroundColor Cyan
    Write-Host "  2 - MP3 192kbps Balanced" -ForegroundColor Cyan
    Write-Host "  3 - MP3 128kbps Small Size" -ForegroundColor Cyan
    Write-Host "  4 - M4A Best quality" -ForegroundColor Cyan
    Write-Host "  0 - Back to main menu" -ForegroundColor Cyan
    Write-Host ""
    
    $choice = Read-Host "Choice 1-4"
    
    switch ($choice) {
        '1' { return '320' }
        '2' { return '192' }
        '3' { return '128' }
        '4' { return 'm4a' }
        '0' { return 'BACK' }
        default { return '320' }
    }
}

# ----------------------------- Core Download Functions ------------------------
function Invoke-VideoDownload {
    param([string]$Url)
    
    $format = Select-VideoQuality
    
    if ($format -eq 'BACK') {
        return
    }
    
    Write-Log 'INFO' 'Starting video download...'
    
    yt-dlp -f $format `
        --merge-output-format mp4 `
        -o "$DownloadDir\videos\%(title)s.%(ext)s" `
        --no-warnings `
        --restrict-filenames `
        --embed-thumbnail `
        --embed-metadata `
        --progress `
        $Url
    
    if ($LASTEXITCODE -eq 0) {
        Write-Log 'INFO' "Video saved to: $DownloadDir\videos\"
        "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | VIDEO | $Url" | Out-File -Append $LogFile
    }
    else {
        Write-Log 'ERROR' 'Download failed.'
    }
}

function Invoke-AudioDownload {
    param([string]$Url)
    
    $quality = Select-AudioQuality
    
    if ($quality -eq 'BACK') {
        return
    }
    
    Write-Log 'INFO' 'Extracting audio...'
    
    if ($quality -eq 'm4a') {
        yt-dlp -x --audio-format m4a `
            -o "$DownloadDir\music\%(title)s.%(ext)s" `
            --embed-thumbnail --embed-metadata `
            --no-warnings --restrict-filenames `
            $Url
    }
    else {
        yt-dlp -x --audio-format mp3 --audio-quality "${quality}K" `
            -o "$DownloadDir\music\%(title)s.%(ext)s" `
            --embed-thumbnail --embed-metadata `
            --no-warnings --restrict-filenames `
            $Url
    }
    
    if ($LASTEXITCODE -eq 0) {
        Write-Log 'INFO' "Audio saved to: $DownloadDir\music\"
        "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') | AUDIO | $Url" | Out-File -Append $LogFile
    }
    else {
        Write-Log 'ERROR' 'Extraction failed.'
    }
}

# ----------------------------- Main Menu --------------------------------------
function Show-MainMenu {
    Write-Host ""
    Write-Host "Paste URL YouTube, SoundCloud, Twitter, etc:" -ForegroundColor White
    $url = Read-Host "> "
    
    if ([string]::IsNullOrWhiteSpace($url)) {
        Write-Log 'WARN' 'Empty input.'
        return
    }
    
    Write-Log 'INFO' 'Validating URL...'
    
    if (-not (Test-Url $url)) {
        Write-Log 'ERROR' 'Invalid URL or video unavailable.'
        return
    }
    
    Write-Host ""
    Write-Host "What do you want to download?" -ForegroundColor White
    Write-Host "  1 - Video" -ForegroundColor Cyan
    Write-Host "  2 - Audio MP3/M4A" -ForegroundColor Cyan
    Write-Host "  3 - Get video info only" -ForegroundColor Cyan
    Write-Host "  0 - New URL" -ForegroundColor Cyan
    Write-Host ""
    
    $action = Read-Host "Choice"
    
    switch ($action) {
        '1' { Invoke-VideoDownload $url }
        '2' { Invoke-AudioDownload $url }
        '3' { yt-dlp --simulate --print title --print duration_string $url }
        '0' { return }
        default { Write-Log 'WARN' 'Invalid choice.' }
    }
}

# ----------------------------- Entry Point ------------------------------------
function Main {
    Test-Dependencies
    
    # Create directories
    New-Item -ItemType Directory -Force -Path "$DownloadDir\videos" | Out-Null
    New-Item -ItemType Directory -Force -Path "$DownloadDir\music" | Out-Null
    New-Item -ItemType File -Force -Path $LogFile | Out-Null
    
    # Main loop
    while ($true) {
        Write-Banner
        Show-MainMenu
        
        Write-Host ""
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Blue
        $quit = Read-Host "Press ENTER to continue or q to quit"
        
        if ($quit -match '^[qQ]$') {
            Write-Host ""
            Write-Host "Exiting... Thanks for using YT-DL!" -ForegroundColor Yellow
            exit 0
        }
    }
}

# Run main
Main