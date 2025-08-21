# Flutter App Runner Script
# This script runs the Flutter app with proper environment settings

Write-Host "🚀 Starting Flutter app with OpenAI Realtime API..." -ForegroundColor Green
Write-Host "📱 Make sure you have:" -ForegroundColor Yellow
Write-Host "   ✓ OpenAI API key with Realtime API access" -ForegroundColor White
Write-Host "   ✓ Updated RealtimeConfig.openAiApiKey in lib/core/config/realtime_config.dart" -ForegroundColor White
Write-Host "   ✓ Android device connected or emulator running" -ForegroundColor White
Write-Host ""

# Add Flutter to PATH if not already there
if (-not ($env:PATH -like "*flutter*")) {
    Write-Host "🔧 Adding Flutter to PATH..." -ForegroundColor Blue
    $env:PATH += ";C:\flutter\bin"
}

# Run Flutter app
Write-Host "▶️ Running Flutter app..." -ForegroundColor Green
flutter run --hot

Write-Host "✅ Flutter app finished" -ForegroundColor Green 