# AMA Maternal Health - Fresh Repository Setup Script
# This script will clean your Git history and prepare for a fresh push

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "AMA Maternal Health - Repository Cleanup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Verify API keys are revoked
Write-Host "STEP 1: Have you revoked your old API keys?" -ForegroundColor Yellow
Write-Host "  - xAI: https://console.x.ai/" -ForegroundColor White
Write-Host "  - Hugging Face: https://huggingface.co/settings/tokens" -ForegroundColor White
Write-Host "  - OpenAI: https://platform.openai.com/api-keys" -ForegroundColor White
Write-Host ""
$revoked = Read-Host "Have you revoked ALL old keys? (yes/no)"

if ($revoked -ne "yes") {
    Write-Host "❌ Please revoke your old API keys first!" -ForegroundColor Red
    Write-Host "This is CRITICAL for security!" -ForegroundColor Red
    exit
}

# Step 2: Verify new keys are in .env files
Write-Host ""
Write-Host "STEP 2: Have you added your NEW API keys to the .env files?" -ForegroundColor Yellow
Write-Host "  - ama_maternal_health/.env" -ForegroundColor White
Write-Host "  - NestJS-backend-with-authentication/.env" -ForegroundColor White
Write-Host ""
$updated = Read-Host "Have you updated the .env files with NEW keys? (yes/no)"

if ($updated -ne "yes") {
    Write-Host "❌ Please update your .env files with new API keys first!" -ForegroundColor Red
    exit
}

# Step 3: Clean Git history
Write-Host ""
Write-Host "STEP 3: Cleaning Git history..." -ForegroundColor Yellow
Write-Host "⚠️  This will delete your current Git history!" -ForegroundColor Red
$confirm = Read-Host "Are you sure you want to continue? (yes/no)"

if ($confirm -ne "yes") {
    Write-Host "❌ Operation cancelled." -ForegroundColor Red
    exit
}

Write-Host ""
Write-Host "Removing old Git history..." -ForegroundColor Cyan
if (Test-Path .git) {
    Remove-Item -Recurse -Force .git
    Write-Host "✅ Old Git history removed" -ForegroundColor Green
}

# Step 4: Initialize fresh repository
Write-Host ""
Write-Host "STEP 4: Initializing fresh repository..." -ForegroundColor Yellow
git init
Write-Host "✅ Fresh Git repository initialized" -ForegroundColor Green

# Step 5: Add all files
Write-Host ""
Write-Host "STEP 5: Adding files..." -ForegroundColor Yellow
git add .
Write-Host "✅ Files added" -ForegroundColor Green

# Step 6: Create initial commit
Write-Host ""
Write-Host "STEP 6: Creating initial commit..." -ForegroundColor Yellow
git commit -m "Initial commit with secure configuration"
Write-Host "✅ Initial commit created" -ForegroundColor Green

# Step 7: Add remote and push
Write-Host ""
Write-Host "STEP 7: Ready to push to GitHub" -ForegroundColor Yellow
Write-Host ""
Write-Host "Run these commands to push:" -ForegroundColor Cyan
Write-Host "  git remote add origin https://github.com/davegerim/AMA-Maternal-Health-Assistant.git" -ForegroundColor White
Write-Host "  git push -u origin main --force" -ForegroundColor White
Write-Host ""
Write-Host "⚠️  Note: Using --force will overwrite your GitHub repository!" -ForegroundColor Yellow
Write-Host ""

$pushNow = Read-Host "Do you want to push now? (yes/no)"

if ($pushNow -eq "yes") {
    Write-Host ""
    Write-Host "Adding remote repository..." -ForegroundColor Cyan
    git remote add origin https://github.com/davegerim/AMA-Maternal-Health-Assistant.git
    
    Write-Host "Pushing to GitHub..." -ForegroundColor Cyan
    git push -u origin main --force
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "✅ SUCCESS! Repository pushed to GitHub" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "Your code is now secure and pushed!" -ForegroundColor Green
    } else {
        Write-Host ""
        Write-Host "❌ Push failed. Please check the error above." -ForegroundColor Red
    }
} else {
    Write-Host ""
    Write-Host "✅ Repository is ready. Push manually when ready." -ForegroundColor Green
}

Write-Host ""
Write-Host "Done! 🎉" -ForegroundColor Cyan
