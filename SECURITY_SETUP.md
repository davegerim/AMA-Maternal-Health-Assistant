# Security Setup Guide

## ⚠️ IMPORTANT: API Key Security

This guide will help you set up the project securely without exposing API keys.

## Step 1: Revoke Exposed API Keys

**IMMEDIATELY revoke these keys that were exposed:**

1. **xAI API Key**: Go to https://console.x.ai/ and revoke the old key
2. **Hugging Face Token**: Go to https://huggingface.co/settings/tokens and revoke the old token
3. **OpenAI API Key**: Go to https://platform.openai.com/api-keys and revoke the old key

## Step 2: Generate New API Keys

Generate fresh API keys from each service:

- **xAI**: https://console.x.ai/
- **Hugging Face**: https://huggingface.co/settings/tokens
- **OpenAI**: https://platform.openai.com/api-keys

## Step 3: Configure Environment Variables

### For Flutter App (ama_maternal_health)

1. Copy the example file:
   ```bash
   copy ama_maternal_health\.env.example ama_maternal_health\.env
   ```

2. Edit `ama_maternal_health/.env` and add your actual keys:
   ```
   OPENAI_API_KEY=your_new_openai_key_here
   HUGGINGFACE_API_TOKEN=your_new_huggingface_token_here
   ```

### For NestJS Backend

1. Copy the example file:
   ```bash
   copy NestJS-backend-with-authentication\.env.example NestJS-backend-with-authentication\.env
   ```

2. Edit `NestJS-backend-with-authentication/.env` and add your actual keys:
   ```
   XAI_API_KEY=your_new_xai_key_here
   POSTGRES_PASSWORD=your_secure_password_here
   ```

## Step 4: Clean Git History and Push

Now that all secrets are removed from the code, follow these steps:

### Option A: Create a New Repository (Recommended)

1. **Delete the current Git history:**
   ```bash
   rmdir /s /q .git
   ```

2. **Initialize a fresh Git repository:**
   ```bash
   git init
   git add .
   git commit -m "Initial commit with secure configuration"
   ```

3. **Create a new GitHub repository** (don't initialize with README)

4. **Push to the new repository:**
   ```bash
   git remote add origin https://github.com/YOUR_USERNAME/YOUR_NEW_REPO.git
   git branch -M main
   git push -u origin main
   ```

### Option B: Force Push to Existing Repository (Use with Caution)

⚠️ **WARNING**: This will overwrite your repository history!

```bash
# Remove the old remote
git remote remove origin

# Delete .git folder and start fresh
rmdir /s /q .git
git init

# Add all files with the new secure configuration
git add .
git commit -m "Initial commit with secure configuration"

# Add your repository
git remote add origin https://github.com/davegerim/AMA-Maternal-Health-Assistant.git

# Force push (this overwrites the repository)
git push -u origin main --force
```

## Step 5: Verify Security

Before pushing, verify no secrets are in your code:

```bash
# Search for potential API keys
findstr /s /i "sk-proj" *
findstr /s /i "xai-" *
findstr /s /i "hf_" *
```

If any results appear in source files (not .env files), DO NOT PUSH!

## Best Practices Going Forward

1. ✅ **NEVER** commit `.env` files
2. ✅ **ALWAYS** use `.env.example` files with placeholder values
3. ✅ **ALWAYS** load secrets from environment variables
4. ✅ **NEVER** hardcode API keys in source code
5. ✅ **ALWAYS** add `.env` to `.gitignore`
6. ✅ **ROTATE** API keys if they're ever exposed

## Verification Checklist

Before pushing to GitHub:

- [ ] All old API keys have been revoked
- [ ] New API keys have been generated
- [ ] `.env` files contain the new keys
- [ ] `.env` files are listed in `.gitignore`
- [ ] No hardcoded secrets in source code
- [ ] `.env.example` files only contain placeholders
- [ ] Git history is clean (no secrets in any commit)

## Need Help?

If you're unsure about any step, ask before pushing to GitHub!
