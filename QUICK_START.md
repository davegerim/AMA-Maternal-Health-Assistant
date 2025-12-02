# Quick Start - Fresh Repository Setup

## 🚀 Ready to Push? Follow These Steps:

### 1. Revoke Old API Keys (CRITICAL!)

Go to these websites and revoke your old keys:
- xAI: https://console.x.ai/
- Hugging Face: https://huggingface.co/settings/tokens  
- OpenAI: https://platform.openai.com/api-keys

### 2. Get New API Keys

Generate fresh keys from the same websites above.

### 3. Update Your .env Files

Edit these files with your NEW keys:
- `ama_maternal_health/.env`
- `NestJS-backend-with-authentication/.env`

### 4. Clean Git History

Run these commands in PowerShell:

```powershell
# Delete old Git history
Remove-Item -Recurse -Force .git

# Start fresh
git init
git add .
git commit -m "Initial commit with secure configuration"
```

### 5. Push to GitHub

```powershell
# Add your repository
git remote add origin https://github.com/davegerim/AMA-Maternal-Health-Assistant.git

# Push (use --force since we're rewriting history)
git push -u origin main --force
```

## ✅ What We Fixed

- ✅ Removed hardcoded xAI API key from `symptom-checker.service.ts`
- ✅ Removed hardcoded Hugging Face token from `huggingface_service.dart`
- ✅ Removed Hugging Face token from documentation
- ✅ Replaced .env files with placeholder values
- ✅ Created .env.example files for reference
- ✅ Updated .gitignore to exclude all .env files
- ✅ Added comprehensive security documentation

## 🔒 Security Checklist

Before pushing, verify:
- [ ] Old API keys are revoked
- [ ] New API keys are in .env files (not in code)
- [ ] .env files show placeholder text only
- [ ] No secrets in any source files

## ⚠️ Important Notes

- The `.env` files now contain placeholders - you MUST add your real keys
- Never commit `.env` files again (they're now in .gitignore)
- Always use `.env.example` as a template for new developers
- If you accidentally expose a key, revoke it immediately

## Need Help?

Read `SECURITY_SETUP.md` for detailed instructions.
