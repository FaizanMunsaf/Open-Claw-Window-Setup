# ⚡ NEON Startup Script
# Starts OpenClaw gateway with local Ollama model

$env:OLLAMA_API_KEY = "ollama-local"

# Get token from config
$configPath = "$env:USERPROFILE\.openclaw\openclaw.json"
$token = ""
if (Test-Path $configPath) {
    try {
        $config = Get-Content $configPath | ConvertFrom-Json
        $token = $config.gateway.auth.token
    } catch {}
}

Write-Host ""
Write-Host "  ⚡ NEON - OpenClaw AI Agent ⚡" -ForegroundColor Cyan
Write-Host "  ════════════════════════════" -ForegroundColor DarkCyan
Write-Host ""
Write-Host "  Model: Qwen3:4b (local via Ollama)" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Dashboard:" -ForegroundColor Green
if ($token) {
    Write-Host "  http://127.0.0.1:18789/#token=$token" -ForegroundColor White
} else {
    Write-Host "  http://127.0.0.1:18789" -ForegroundColor White
}
Write-Host ""
Write-Host "  Starting gateway..." -ForegroundColor Gray
Write-Host ""

# Start the gateway
pnpm dlx openclaw gateway
