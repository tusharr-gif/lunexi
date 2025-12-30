# Quick Start Script for MyHost Application

Write-Host "🚀 Starting MyHost Application..." -ForegroundColor Cyan
Write-Host ""

# Check if Node.js is installed
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js detected: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Node.js is not installed!" -ForegroundColor Red
    Write-Host "Please install Node.js from https://nodejs.org/" -ForegroundColor Yellow
    exit 1
}

# Navigate to client directory
Write-Host ""
Write-Host "📦 Installing client dependencies..." -ForegroundColor Cyan
Set-Location -Path "$PSScriptRoot\client"

if (-not (Test-Path "node_modules")) {
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Failed to install client dependencies" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "✓ Client dependencies already installed" -ForegroundColor Green
}

# Navigate to server directory
Write-Host ""
Write-Host "📦 Installing server dependencies..." -ForegroundColor Cyan
Set-Location -Path "$PSScriptRoot\server"

if (-not (Test-Path "node_modules")) {
    npm install
    if ($LASTEXITCODE -ne 0) {
        Write-Host "✗ Failed to install server dependencies" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "✓ Server dependencies already installed" -ForegroundColor Green
}

# Check for .env file
if (-not (Test-Path ".env")) {
    Write-Host ""
    Write-Host "⚠️  No .env file found in server directory" -ForegroundColor Yellow
    Write-Host "Creating .env from .env.example..." -ForegroundColor Yellow
    
    if (Test-Path ".env.example") {
        Copy-Item ".env.example" ".env"
        Write-Host "✓ Created .env file - Please configure it with your settings" -ForegroundColor Green
        Write-Host "  Required: JWT_SECRET, DB_HOST, DB_USER, DB_PASSWORD, DB_NAME" -ForegroundColor Cyan
    }
}

Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  🎉 Setup Complete!" -ForegroundColor Green
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "To start the application:" -ForegroundColor White
Write-Host ""
Write-Host "  Terminal 1 (Backend):" -ForegroundColor Cyan
Write-Host "    cd server" -ForegroundColor White
Write-Host "    npm start" -ForegroundColor White
Write-Host ""
Write-Host "  Terminal 2 (Frontend):" -ForegroundColor Cyan
Write-Host "    cd client" -ForegroundColor White
Write-Host "    npm run dev" -ForegroundColor White
Write-Host ""
Write-Host "Then open: http://localhost:5173" -ForegroundColor Green
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "Press any key to start the frontend dev server..." -ForegroundColor Yellow
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

# Start frontend dev server
Set-Location -Path "$PSScriptRoot\client"
Write-Host ""
Write-Host "🌐 Starting frontend dev server..." -ForegroundColor Cyan
npm run dev
