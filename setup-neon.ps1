# ⚡ NEON - OpenClaw Automated Setup Script
# Run this on a fresh Windows laptop to set up everything automatically

$ErrorActionPreference = "Stop"

# ═══════════════════════════════════════════════════════════════════════════════
# HELPER FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════════

function Write-Banner {
    Clear-Host
    Write-Host ""
    Write-Host "  ██████╗ ██████╗ ███████╗███╗   ██╗ ██████╗██╗      █████╗ ██╗    ██╗" -ForegroundColor Cyan
    Write-Host " ██╔═══██╗██╔══██╗██╔════╝████╗  ██║██╔════╝██║     ██╔══██╗██║    ██║" -ForegroundColor Cyan
    Write-Host " ██║   ██║██████╔╝█████╗  ██╔██╗ ██║██║     ██║     ███████║██║ █╗ ██║" -ForegroundColor Cyan
    Write-Host " ██║   ██║██╔═══╝ ██╔══╝  ██║╚██╗██║██║     ██║     ██╔══██║██║███╗██║" -ForegroundColor Cyan
    Write-Host " ╚██████╔╝██║     ███████╗██║ ╚████║╚██████╗███████╗██║  ██║╚███╔███╔╝" -ForegroundColor Cyan
    Write-Host "  ╚═════╝ ╚═╝     ╚══════╝╚═╝  ╚═══╝ ╚═════╝╚══════╝╚═╝  ╚═╝ ╚══╝╚══╝ " -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  ⚡ NEON Setup Wizard ⚡" -ForegroundColor Yellow
    Write-Host "  ════════════════════════════════════════════════════════════════" -ForegroundColor DarkGray
    Write-Host ""
}

function Write-Step {
    param([string]$Message)
    Write-Host "  [" -NoNewline -ForegroundColor DarkGray
    Write-Host "•" -NoNewline -ForegroundColor Green
    Write-Host "] " -NoNewline -ForegroundColor DarkGray
    Write-Host $Message -ForegroundColor White
}

function Write-Info {
    param([string]$Message)
    Write-Host "  [" -NoNewline -ForegroundColor DarkGray
    Write-Host "i" -NoNewline -ForegroundColor Cyan
    Write-Host "] " -NoNewline -ForegroundColor DarkGray
    Write-Host $Message -ForegroundColor Gray
}

function Write-Error-Custom {
    param([string]$Message)
    Write-Host "  [" -NoNewline -ForegroundColor DarkGray
    Write-Host "✗" -NoNewline -ForegroundColor Red
    Write-Host "] " -NoNewline -ForegroundColor DarkGray
    Write-Host $Message -ForegroundColor Red
}

function Write-Success {
    param([string]$Message)
    Write-Host "  [" -NoNewline -ForegroundColor DarkGray
    Write-Host "✓" -NoNewline -ForegroundColor Green
    Write-Host "] " -NoNewline -ForegroundColor DarkGray
    Write-Host $Message -ForegroundColor Green
}

function Get-GPUInfo {
    $gpu = Get-CimInstance -ClassName Win32_VideoController | Where-Object { $_.Name -match "NVIDIA|AMD|Radeon" } | Select-Object -First 1
    if ($gpu) {
        $vram = [math]::Round($gpu.AdapterRAM / 1GB, 1)
        return @{
            HasGPU = $true
            Name = $gpu.Name
            VRAM = $vram
        }
    }
    return @{
        HasGPU = $false
        Name = "Integrated/CPU Only"
        VRAM = 0
    }
}

function Get-RAMInfo {
    $ram = Get-CimInstance -ClassName Win32_ComputerSystem
    return [math]::Round($ram.TotalPhysicalMemory / 1GB, 0)
}

function Test-CommandExists {
    param([string]$Command)
    $null = Get-Command $Command -ErrorAction SilentlyContinue
    return $?
}

# ═══════════════════════════════════════════════════════════════════════════════
# INSTALLATION FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════════

function Install-NodeJS {
    Write-Step "Checking Node.js..."
    
    if (Test-CommandExists "node") {
        $nodeVersion = (node --version) -replace "v", ""
        $majorVersion = [int]($nodeVersion.Split(".")[0])
        
        if ($majorVersion -ge 22) {
            Write-Success "Node.js v$nodeVersion is installed (22+ required)"
            return $true
        } else {
            Write-Info "Node.js v$nodeVersion found, but v22+ is required"
        }
    }
    
    # Check for nvm
    if (Test-CommandExists "nvm") {
        Write-Step "Installing Node.js 22 via nvm..."
        nvm install 22
        nvm use 22
        Write-Success "Node.js 22 installed"
        return $true
    }
    
    # Install via winget
    Write-Step "Installing Node.js 22 via winget..."
    winget install OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
    
    # Refresh PATH
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
    
    Write-Success "Node.js installed"
    return $true
}

function Install-Pnpm {
    Write-Step "Checking pnpm..."
    
    if (Test-CommandExists "pnpm") {
        Write-Success "pnpm is already installed"
        return $true
    }
    
    Write-Step "Installing pnpm..."
    npm install -g pnpm
    Write-Success "pnpm installed"
    return $true
}

function Install-Ollama {
    Write-Step "Checking Ollama..."
    
    if (Test-CommandExists "ollama") {
        Write-Success "Ollama is already installed"
        return $true
    }
    
    Write-Step "Installing Ollama via winget..."
    winget install Ollama.Ollama --accept-package-agreements --accept-source-agreements
    
    # Refresh PATH
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
    
    Write-Success "Ollama installed"
    return $true
}

function Setup-OpenClaw {
    Write-Step "Setting up OpenClaw..."
    
    $scriptDir = Split-Path -Parent $MyInvocation.ScriptName
    if (-not $scriptDir) { $scriptDir = Get-Location }
    
    Set-Location $scriptDir
    pnpm dlx openclaw setup --yes 2>$null
    
    Write-Success "OpenClaw configured"
    return $true
}

# ═══════════════════════════════════════════════════════════════════════════════
# MODEL SETUP FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════════

function Setup-LocalModel {
    param([hashtable]$GPUInfo, [int]$RAM)
    
    Write-Host ""
    Write-Host "  ┌─────────────────────────────────────────────────────────────┐" -ForegroundColor DarkCyan
    Write-Host "  │  LOCAL MODEL SETUP                                          │" -ForegroundColor Cyan
    Write-Host "  └─────────────────────────────────────────────────────────────┘" -ForegroundColor DarkCyan
    Write-Host ""
    
    # Display system specs
    Write-Info "Your System Specs:"
    Write-Host "      GPU: $($GPUInfo.Name)" -ForegroundColor Yellow
    if ($GPUInfo.HasGPU) {
        Write-Host "      VRAM: ~$($GPUInfo.VRAM) GB" -ForegroundColor Yellow
    }
    Write-Host "      RAM: $RAM GB" -ForegroundColor Yellow
    Write-Host ""
    
    # Recommend models based on specs
    Write-Host "  Available Local Models:" -ForegroundColor White
    Write-Host ""
    
    $models = @()
    
    # Always available - tiny models
    $models += @{ Id = 1; Name = "llama3.2:1b"; Size = "1.3 GB"; Desc = "Fast, basic tasks"; Recommended = ($RAM -lt 8) }
    $models += @{ Id = 2; Name = "llama3.2:latest"; Size = "2.0 GB"; Desc = "Good balance"; Recommended = $false }
    $models += @{ Id = 3; Name = "qwen3:4b"; Size = "2.5 GB"; Desc = "Strong reasoning (RECOMMENDED)"; Recommended = ($RAM -ge 8) }
    
    if ($RAM -ge 16 -or ($GPUInfo.HasGPU -and $GPUInfo.VRAM -ge 6)) {
        $models += @{ Id = 4; Name = "llama3.1:8b"; Size = "4.7 GB"; Desc = "Powerful, slower"; Recommended = ($RAM -ge 16) }
        $models += @{ Id = 5; Name = "codellama:7b"; Size = "3.8 GB"; Desc = "Code specialist"; Recommended = $false }
    }
    
    if ($RAM -ge 32 -or ($GPUInfo.HasGPU -and $GPUInfo.VRAM -ge 12)) {
        $models += @{ Id = 6; Name = "llama3.1:70b"; Size = "40 GB"; Desc = "Best quality"; Recommended = ($RAM -ge 64) }
    }
    
    foreach ($model in $models) {
        $rec = if ($model.Recommended) { " ← RECOMMENDED" } else { "" }
        $color = if ($model.Recommended) { "Green" } else { "White" }
        Write-Host "      [$($model.Id)] $($model.Name) ($($model.Size)) - $($model.Desc)$rec" -ForegroundColor $color
    }
    
    Write-Host ""
    $choice = Read-Host "  Select model (1-$($models.Count))"
    
    $selectedModel = $models | Where-Object { $_.Id -eq [int]$choice } | Select-Object -First 1
    if (-not $selectedModel) {
        $selectedModel = $models | Where-Object { $_.Recommended } | Select-Object -First 1
        if (-not $selectedModel) { $selectedModel = $models[1] }
    }
    
    Write-Host ""
    Write-Step "Installing Ollama..."
    Install-Ollama
    
    Write-Host ""
    Write-Step "Pulling $($selectedModel.Name)... (this may take a few minutes)"
    ollama pull $selectedModel.Name
    
    Write-Host ""
    Write-Step "Configuring OpenClaw for local model..."
    
    # Set environment variable
    setx OLLAMA_API_KEY "ollama-local" | Out-Null
    $env:OLLAMA_API_KEY = "ollama-local"
    
    # Configure OpenClaw
    pnpm dlx openclaw models set "ollama/$($selectedModel.Name)"
    
    # Add auth profile
    $authProfilesPath = "$env:USERPROFILE\.openclaw\agents\main\agent\auth-profiles.json"
    $authProfiles = @{
        version = 1
        profiles = @{
            "ollama:manual" = @{
                type = "token"
                provider = "ollama"
                token = "ollama-local"
            }
        }
    }
    $authProfiles | ConvertTo-Json -Depth 10 | Set-Content $authProfilesPath -Encoding UTF8
    
    Write-Success "Local model configured: ollama/$($selectedModel.Name)"
    
    return "ollama/$($selectedModel.Name)"
}

function Setup-ThirdPartyModel {
    Write-Host ""
    Write-Host "  ┌─────────────────────────────────────────────────────────────┐" -ForegroundColor DarkCyan
    Write-Host "  │  THIRD-PARTY MODEL SETUP                                    │" -ForegroundColor Cyan
    Write-Host "  └─────────────────────────────────────────────────────────────┘" -ForegroundColor DarkCyan
    Write-Host ""
    
    Write-Host "  Select Provider:" -ForegroundColor White
    Write-Host ""
    Write-Host "      [1] OpenAI (GPT-4o, GPT-4o-mini)" -ForegroundColor Green
    Write-Host "      [2] Anthropic Claude (Claude 3.5 Sonnet, Claude 3 Opus)" -ForegroundColor Magenta
    Write-Host "      [3] Google Gemini (Gemini 1.5 Pro, Gemini 1.5 Flash)" -ForegroundColor Blue
    Write-Host ""
    
    $providerChoice = Read-Host "  Select provider (1-3)"
    
    switch ($providerChoice) {
        "1" { return Setup-OpenAI }
        "2" { return Setup-Claude }
        "3" { return Setup-Gemini }
        default { return Setup-OpenAI }
    }
}

function Setup-OpenAI {
    Write-Host ""
    Write-Host "  ┌─ OpenAI Setup ─────────────────────────────────────────────┐" -ForegroundColor Green
    Write-Host ""
    Write-Info "Get your API key from: https://platform.openai.com/api-keys"
    Write-Host ""
    
    $apiKey = Read-Host "  Enter your OpenAI API key (sk-...)"
    
    if (-not $apiKey -or -not $apiKey.StartsWith("sk-")) {
        Write-Error-Custom "Invalid API key format. Should start with 'sk-'"
        return $null
    }
    
    Write-Host ""
    Write-Host "  Select Model:" -ForegroundColor White
    Write-Host "      [1] gpt-4o (Best, $5/1M tokens)" -ForegroundColor Green
    Write-Host "      [2] gpt-4o-mini (Fast & cheap, $0.15/1M tokens)" -ForegroundColor Yellow
    Write-Host "      [3] gpt-4-turbo (Powerful, $10/1M tokens)" -ForegroundColor White
    Write-Host ""
    
    $modelChoice = Read-Host "  Select model (1-3)"
    
    $model = switch ($modelChoice) {
        "1" { "openai/gpt-4o" }
        "2" { "openai/gpt-4o-mini" }
        "3" { "openai/gpt-4-turbo" }
        default { "openai/gpt-4o" }
    }
    
    Write-Host ""
    Write-Step "Configuring OpenAI..."
    
    # Set environment variable
    setx OPENAI_API_KEY $apiKey | Out-Null
    $env:OPENAI_API_KEY = $apiKey
    
    # Add auth profile
    $authProfilesPath = "$env:USERPROFILE\.openclaw\agents\main\agent\auth-profiles.json"
    $authProfiles = @{
        version = 1
        profiles = @{
            "openai:manual" = @{
                type = "token"
                provider = "openai"
                token = $apiKey
            }
        }
    }
    $authProfiles | ConvertTo-Json -Depth 10 | Set-Content $authProfilesPath -Encoding UTF8
    
    # Set model
    pnpm dlx openclaw models set $model
    
    Write-Success "OpenAI configured: $model"
    
    return $model
}

function Setup-Claude {
    Write-Host ""
    Write-Host "  ┌─ Anthropic Claude Setup ───────────────────────────────────┐" -ForegroundColor Magenta
    Write-Host ""
    Write-Info "Get your API key from: https://console.anthropic.com/settings/keys"
    Write-Host ""
    
    $apiKey = Read-Host "  Enter your Anthropic API key (sk-ant-...)"
    
    if (-not $apiKey) {
        Write-Error-Custom "API key cannot be empty"
        return $null
    }
    
    Write-Host ""
    Write-Host "  Select Model:" -ForegroundColor White
    Write-Host "      [1] claude-3-5-sonnet-latest (Best value)" -ForegroundColor Green
    Write-Host "      [2] claude-3-opus-latest (Most powerful)" -ForegroundColor Magenta
    Write-Host "      [3] claude-3-haiku-latest (Fast & cheap)" -ForegroundColor Yellow
    Write-Host ""
    
    $modelChoice = Read-Host "  Select model (1-3)"
    
    $model = switch ($modelChoice) {
        "1" { "anthropic/claude-3-5-sonnet-latest" }
        "2" { "anthropic/claude-3-opus-latest" }
        "3" { "anthropic/claude-3-haiku-latest" }
        default { "anthropic/claude-3-5-sonnet-latest" }
    }
    
    Write-Host ""
    Write-Step "Configuring Claude..."
    
    # Set environment variable
    setx ANTHROPIC_API_KEY $apiKey | Out-Null
    $env:ANTHROPIC_API_KEY = $apiKey
    
    # Add auth profile
    $authProfilesPath = "$env:USERPROFILE\.openclaw\agents\main\agent\auth-profiles.json"
    $authProfiles = @{
        version = 1
        profiles = @{
            "anthropic:manual" = @{
                type = "token"
                provider = "anthropic"
                token = $apiKey
            }
        }
    }
    $authProfiles | ConvertTo-Json -Depth 10 | Set-Content $authProfilesPath -Encoding UTF8
    
    # Set model
    pnpm dlx openclaw models set $model
    
    Write-Success "Claude configured: $model"
    
    return $model
}

function Setup-Gemini {
    Write-Host ""
    Write-Host "  ┌─ Google Gemini Setup ──────────────────────────────────────┐" -ForegroundColor Blue
    Write-Host ""
    Write-Info "Get your API key from: https://aistudio.google.com/apikey"
    Write-Host ""
    
    $apiKey = Read-Host "  Enter your Google AI API key"
    
    if (-not $apiKey) {
        Write-Error-Custom "API key cannot be empty"
        return $null
    }
    
    Write-Host ""
    Write-Host "  Select Model:" -ForegroundColor White
    Write-Host "      [1] gemini-1.5-pro (Best quality)" -ForegroundColor Green
    Write-Host "      [2] gemini-1.5-flash (Fast & efficient)" -ForegroundColor Yellow
    Write-Host "      [3] gemini-2.0-flash (Latest)" -ForegroundColor Cyan
    Write-Host ""
    
    $modelChoice = Read-Host "  Select model (1-3)"
    
    $model = switch ($modelChoice) {
        "1" { "google/gemini-1.5-pro" }
        "2" { "google/gemini-1.5-flash" }
        "3" { "google/gemini-2.0-flash" }
        default { "google/gemini-1.5-pro" }
    }
    
    Write-Host ""
    Write-Step "Configuring Gemini..."
    
    # Set environment variable
    setx GEMINI_API_KEY $apiKey | Out-Null
    $env:GEMINI_API_KEY = $apiKey
    
    # Add auth profile
    $authProfilesPath = "$env:USERPROFILE\.openclaw\agents\main\agent\auth-profiles.json"
    $authProfiles = @{
        version = 1
        profiles = @{
            "google:manual" = @{
                type = "token"
                provider = "google"
                token = $apiKey
            }
        }
    }
    $authProfiles | ConvertTo-Json -Depth 10 | Set-Content $authProfilesPath -Encoding UTF8
    
    # Set model
    pnpm dlx openclaw models set $model
    
    Write-Success "Gemini configured: $model"
    
    return $model
}

# ═══════════════════════════════════════════════════════════════════════════════
# MAIN SCRIPT
# ═══════════════════════════════════════════════════════════════════════════════

Write-Banner

# Detect system specs
$gpuInfo = Get-GPUInfo
$ram = Get-RAMInfo

Write-Info "Detecting your system..."
Write-Host "      GPU: $($gpuInfo.Name)" -ForegroundColor Gray
Write-Host "      RAM: $ram GB" -ForegroundColor Gray
Write-Host ""

# Step 1: Install prerequisites
Write-Host "  ┌─────────────────────────────────────────────────────────────┐" -ForegroundColor DarkCyan
Write-Host "  │  STEP 1: Installing Prerequisites                          │" -ForegroundColor Cyan
Write-Host "  └─────────────────────────────────────────────────────────────┘" -ForegroundColor DarkCyan
Write-Host ""

Install-NodeJS
Install-Pnpm

Write-Host ""

# Step 2: Setup OpenClaw
Write-Host "  ┌─────────────────────────────────────────────────────────────┐" -ForegroundColor DarkCyan
Write-Host "  │  STEP 2: Setting Up OpenClaw                                │" -ForegroundColor Cyan
Write-Host "  └─────────────────────────────────────────────────────────────┘" -ForegroundColor DarkCyan
Write-Host ""

Setup-OpenClaw

Write-Host ""

# Step 3: Choose model type
Write-Host "  ┌─────────────────────────────────────────────────────────────┐" -ForegroundColor DarkCyan
Write-Host "  │  STEP 3: Choose Your AI Model                               │" -ForegroundColor Cyan
Write-Host "  └─────────────────────────────────────────────────────────────┘" -ForegroundColor DarkCyan
Write-Host ""

Write-Host "  How would you like to run NEON?" -ForegroundColor White
Write-Host ""
Write-Host "      [1] 🖥️  LOCAL MODEL (Free, Private, Runs on your PC)" -ForegroundColor Green
Write-Host "          Best for: Privacy, no internet needed, free forever"
Write-Host "          Requires: Ollama + downloaded model"
Write-Host ""
Write-Host "      [2] ☁️  CLOUD MODEL (Paid API, More Powerful)" -ForegroundColor Cyan
Write-Host "          Best for: Maximum quality, complex tasks"
Write-Host "          Options: OpenAI, Claude, Gemini"
Write-Host ""

$modelType = Read-Host "  Select option (1 or 2)"

$configuredModel = switch ($modelType) {
    "1" { Setup-LocalModel -GPUInfo $gpuInfo -RAM $ram }
    "2" { Setup-ThirdPartyModel }
    default { Setup-LocalModel -GPUInfo $gpuInfo -RAM $ram }
}

if (-not $configuredModel) {
    Write-Error-Custom "Model setup failed. Please run the script again."
    exit 1
}

# Step 4: Generate gateway token
Write-Host ""
Write-Host "  ┌─────────────────────────────────────────────────────────────┐" -ForegroundColor DarkCyan
Write-Host "  │  STEP 4: Finalizing Setup                                   │" -ForegroundColor Cyan
Write-Host "  └─────────────────────────────────────────────────────────────┘" -ForegroundColor DarkCyan
Write-Host ""

Write-Step "Configuring gateway..."

# Set gateway mode
pnpm dlx openclaw config set gateway.mode local 2>$null

Write-Success "Setup complete!"

# Final summary
Write-Host ""
Write-Host "  ╔═════════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "  ║                                                             ║" -ForegroundColor Green
Write-Host "  ║   ⚡ NEON IS READY! ⚡                                       ║" -ForegroundColor Green
Write-Host "  ║                                                             ║" -ForegroundColor Green
Write-Host "  ╚═════════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "  Model: $configuredModel" -ForegroundColor Yellow
Write-Host ""
Write-Host "  To start NEON, run:" -ForegroundColor White
Write-Host "      .\start-neon.ps1" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Or manually:" -ForegroundColor White
Write-Host "      pnpm dlx openclaw gateway" -ForegroundColor Gray
Write-Host ""
Write-Host "  Dashboard will be available at:" -ForegroundColor White
Write-Host "      http://127.0.0.1:18789" -ForegroundColor Cyan
Write-Host ""

# Ask to start now
$startNow = Read-Host "  Start NEON now? (y/n)"

if ($startNow -eq "y" -or $startNow -eq "Y") {
    Write-Host ""
    Write-Step "Starting NEON..."
    Write-Host ""
    
    # Update start script with correct model
    $startScript = @"
# ⚡ NEON Startup Script
`$env:OLLAMA_API_KEY = "ollama-local"

Write-Host ""
Write-Host "  ⚡ NEON - OpenClaw AI Agent ⚡" -ForegroundColor Cyan
Write-Host "  Model: $configuredModel" -ForegroundColor Yellow
Write-Host "  Dashboard: http://127.0.0.1:18789" -ForegroundColor Green
Write-Host ""

pnpm dlx openclaw gateway
"@
    $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    if (-not $scriptDir) { $scriptDir = Get-Location }
    $startScript | Set-Content "$scriptDir\start-neon.ps1" -Encoding UTF8
    
    # Start gateway
    pnpm dlx openclaw gateway
}
