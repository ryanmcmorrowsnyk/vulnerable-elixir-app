# Vulnerable Elixir/Phoenix Application

**⚠️ WARNING: Intentionally vulnerable - NEVER deploy to production!**

## 🎯 Purpose

- **200+ dependency vulnerabilities**
- **18 code-level vulnerabilities** (OWASP Top 10)

## 📊 Vulnerabilities

### Dependencies (SCA)
- **40+ vulnerable Hex packages** from 2019
- Phoenix 1.4.9, Plug 1.8, HTTPoison 1.5
- Expected **200+ total vulnerabilities**

### Code (SAST) - 18 Vulnerabilities

1. SQL Injection - router.ex:63
2. Command Injection - router.ex:75
3. Path Traversal - router.ex:86
4. XSS - router.ex:107
5. SSRF - router.ex:118
6. Code Injection - router.ex:138
7. Mass Assignment - router.ex:149
8. IDOR - router.ex:168
9. Missing Authentication - router.ex:181
10. Sensitive Data Exposure - router.ex:192
11. Open Redirect - router.ex:205
12. Weak Cryptography - MD5 - router.ex:216
13. Insecure Randomness - router.ex:227
14. Hardcoded Credentials - router.ex:8-11, 237
15. Information Exposure - router.ex:255
16. Missing Rate Limiting - router.ex:266
17. Module attributes as secrets - router.ex:8-11
18. Exposed Secrets - .env

## 🚀 Setup

```bash
git clone https://github.com/YOUR_USERNAME/vulnerable-elixir-app.git
cd vulnerable-elixir-app

mix deps.get
mix run --no-halt
```

Access: `http://localhost:4000`

## 🔍 Testing

```bash
snyk test
# Expected: 200+ vulnerabilities
```

## 📚 Endpoints

- POST /api/login - SQL Injection
- GET /api/exec?cmd=ls - Command Injection
- GET /api/files?filename=test.txt - Path Traversal
- GET /api/search?query=test - XSS
- GET /api/proxy?url=http://example.com - SSRF
- POST /api/eval - Code Injection
- POST /api/register - Mass Assignment
- GET /api/users/:id - IDOR
- DELETE /api/admin/users/:id - Missing Auth
- GET /api/debug - Sensitive Data Exposure
- And 6 more...

## ⚠️ Security Notice

Educational use only. DO NOT deploy to production.

MIT License - Testing purposes only.
