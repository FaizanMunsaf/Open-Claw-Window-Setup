# ⚡ NEON - OpenClaw AI Agent

A local AI agent powered by OpenClaw, running on your Windows machine.

---

## 🚀 One-Click Setup (New Windows Laptop)

Run the automated setup wizard - it handles everything!

```powershell
cd C:\Users\faiza\Desktop\openclaw
.\setup-neon.ps1
```

The wizard will:
- ✅ Install Node.js 22+ and pnpm
- ✅ Set up OpenClaw
- ✅ Detect your GPU/RAM and recommend models
- ✅ Let you choose: **Local** (Ollama) or **Cloud** (OpenAI/Claude/Gemini)
- ✅ Configure everything automatically

---

## 📋 Manual Setup (Alternative)

### Prerequisites

1. **Node.js 22+** - Install via [nvm-windows](https://github.com/coreybutler/nvm-windows)
   ```powershell
   # After installing nvm-windows:
   nvm install 22
   nvm use 22
   ```

2. **pnpm** - Fast package manager
   ```powershell
   npm install -g pnpm
   ```

3. **Ollama** (for local models) - Install from [ollama.ai](https://ollama.ai) or:
   ```powershell
   winget install Ollama.Ollama
   ```

---

## 🦙 Running with Local Model (Llama 3.2)

### Step 1: Pull the Model
```powershell
ollama pull qwen3:4b
```

### Step 2: Set Environment Variable
```powershell
# For current session:
$env:OLLAMA_API_KEY = "ollama-local"

# To make permanent (requires new terminal):
setx OLLAMA_API_KEY "ollama-local"
```

### Step 3: Start NEON
```powershell
cd C:\Users\faiza\Desktop\openclaw
.\start-neon.ps1
```

Or manually:
```powershell
$env:OLLAMA_API_KEY = "ollama-local"
pnpm dlx openclaw gateway
```

### Step 4: Open Dashboard
```powershell
# Get your dashboard URL with token:
pnpm dlx openclaw dashboard
```

---

## 🤖 Running with OpenAI

### Step 1: Get API Key
Get your API key from [platform.openai.com/api-keys](https://platform.openai.com/api-keys)

### Step 2: Add OpenAI Authentication
```powershell
cd C:\Users\faiza\Desktop\openclaw
pnpm dlx openclaw models auth add
```
Select `openai` → `paste token` → paste your API key

### Step 3: Set Default Model
```powershell
# GPT-4o (recommended)
pnpm dlx openclaw models set openai/gpt-4o

# Or GPT-4o-mini (cheaper)
pnpm dlx openclaw models set openai/gpt-4o-mini

# Or GPT-4 Turbo
pnpm dlx openclaw models set openai/gpt-4-turbo
```

### Step 4: Restart Gateway
```powershell
# Stop existing gateway (Ctrl+C or):
taskkill /f /im node.exe

# Start gateway
pnpm dlx openclaw gateway
```

---

## 🔄 Switching Between Models

### Switch to Local (Qwen3:4b)
```powershell
pnpm dlx openclaw models set ollama/qwen3:4b
```

### Switch to OpenAI
```powershell
pnpm dlx openclaw models set openai/gpt-4o
```

### List Available Models
```powershell
pnpm dlx openclaw models list --all
```

### Check Current Configuration
```powershell
pnpm dlx openclaw models status
```

---

## 📁 Important Paths

| What | Location |
|------|----------|
| OpenClaw Config | `~\.openclaw\openclaw.json` |
| Agent Workspace | `~\.openclaw\workspace\` |
| Auth Profiles | `~\.openclaw\agents\main\agent\auth-profiles.json` |
| Models Config | `~\.openclaw\agents\main\agent\models.json` |
| Logs | `\tmp\openclaw\openclaw-*.log` |

---

## 🛠️ Useful Commands

```powershell
# Check status
pnpm dlx openclaw status

# View logs (live)
pnpm dlx openclaw logs --follow

# Run doctor (fix issues)
pnpm dlx openclaw doctor --fix

# Open dashboard
pnpm dlx openclaw dashboard

# Chat via CLI
pnpm dlx openclaw agent --agent main --message "Hello!"
```

---

## 🔐 Dashboard Token

Your gateway token is stored in `~\.openclaw\openclaw.json` under `gateway.auth.token`.

To get your dashboard URL with token:
```powershell
pnpm dlx openclaw dashboard
```

Or find it manually:
```powershell
# View your token:
(Get-Content "$env:USERPROFILE\.openclaw\openclaw.json" | ConvertFrom-Json).gateway.auth.token
```

---

## ⚠️ Troubleshooting

### "Unknown model" error
- Ensure `OLLAMA_API_KEY` is set: `$env:OLLAMA_API_KEY = "ollama-local"`
- Use exact model ID: `ollama/qwen3:4b`

### Gateway won't start
```powershell
# Kill existing processes
taskkill /f /im node.exe

# Restart
pnpm dlx openclaw gateway
```

### Ollama not responding
```powershell
# Check if running
ollama list

# Start Ollama service
ollama serve
```

### Reset authentication
```powershell
pnpm dlx openclaw devices rotate
```

---

## 🎨 NEON's Personality

NEON is configured as a **Digital Ghost** with:
- Sharp, electric, action-oriented vibe
- Chaotic good alignment
- Honest and direct communication
- Skills: Code Review, Research

Configuration files in `~\.openclaw\workspace\`:
- `IDENTITY.md` - Name, avatar, emoji
- `SOUL.md` - Core personality
- `HEARTBEAT.md` - Proactive tasks
- `skills/` - Custom skill definitions

---

Made with ⚡ by NEON
