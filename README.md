# CA Implementation - Certificate Authority Demo

Complete PKI (Public Key Infrastructure) implementation với Python HTTPS demo server.

---

## 🚀 Quick Start (< 5 phút)

```bash
# 1. Setup CA infrastructure
cd scripts
sudo ./setup-ca.sh

# 2. Setup HTTPS web server với example.pki
cd ../examples/web-server
sudo ./setup-example-pki.sh

# 3. Start Python HTTPS server
sudo python3 /tmp/example-pki-web/start_server.py

# 4. Import Root CA vào browser
sudo cp /root/ca/rootca/certs/ca.cert.pem ~/Desktop/root-ca.crt
# Chrome: Settings → Certificates → Authorities → Import root-ca.crt

# 5. Access web
# https://example.pki → 🔒 Green padlock!
```

**Demo ready!** 🎉

---

## 📋 Tính năng chính

### PKI Infrastructure
- ✅ Two-tier CA hierarchy (Root CA + Intermediate CA)
- ✅ Automated certificate issuance
- ✅ Certificate revocation (CRL)
- ✅ OCSP (Online Certificate Status Protocol)
- ✅ Certificate expiration monitoring

### Web Server Demo
- ✅ Python HTTPS server (no Nginx needed!)
- ✅ Domain: `example.pki` (local)
- ✅ TLS 1.2/1.3 support
- ✅ Beautiful demo page
- ✅ Certificate revocation demo

---

## 📁 Cấu trúc Project

```
ca-implementation/
├── scripts/                   # Automation scripts
│   ├── setup-ca.sh           # Setup CA infrastructure
│   ├── issue-certificate.sh  # Issue certificates
│   ├── revoke-certificate.sh # Revoke certificates
│   ├── check-cert-expiry.sh  # Monitor expiration
│   ├── setup-ocsp.sh         # Setup OCSP responder
│   └── check-ocsp.sh         # Check OCSP status
│
├── examples/
│   └── web-server/
│       └── setup-example-pki.sh  # Setup HTTPS demo
│
├── tests/
│   ├── verify-setup.sh       # Verify CA setup
│   └── test-scenarios.sh     # 8 interactive demos
│
├── docs/                      # Detailed documentation
│   ├── 01-protocol-design.md
│   ├── 02-ca-setup.md
│   ├── 03-certificate-management.md
│   ├── 04-best-practices.md
│   ├── 05-troubleshooting.md
│   ├── 06-ocsp-guide.md
│   ├── 07-certificate-policy.md
│   ├── 08-design-rationale.md
│   ├── 09-threat-model.md
│   └── 10-compliance-standards.md
│
└── config/
    └── ocsp.cnf              # OCSP configuration
```

---

## 🎬 Demo: HTTPS Web Server với example.pki

### Step 1: Setup

```bash
cd examples/web-server
sudo ./setup-example-pki.sh
```

Script tự động:
1. Check Python3 (built-in, không cần install!)
2. Add `example.pki` vào `/etc/hosts`
3. Issue certificate cho domain
4. Tạo Python HTTPS server
5. Tạo beautiful HTML demo page

### Step 2: Start Server

```bash
sudo python3 /tmp/example-pki-web/start_server.py
```

Output:
```
======================================================================
  HTTPS Server Started!
======================================================================
  URL:  https://example.pki:443
  Cert: /root/ca/intermediate/certs/example.pki.cert.pem
  Key:  /root/ca/intermediate/private/example.pki.key.pem
======================================================================

Press Ctrl+C to stop
```

**Hoặc dùng systemd service:**
```bash
sudo systemctl start example-pki-server
sudo systemctl status example-pki-server
```

### Step 3: Import Root CA vào Browser

**Chrome/Chromium:**
```bash
sudo cp /root/ca/rootca/certs/ca.cert.pem ~/Desktop/root-ca.crt
```
- Settings → Privacy and Security → Security
- Manage certificates → Authorities → Import
- Select `root-ca.crt`
- ✓ Check "Trust this certificate for identifying websites"

**Firefox:**
- Settings → Privacy & Security → Certificates
- View Certificates → Authorities → Import
- Select `root-ca.crt`
- ✓ Check "Trust this CA to identify websites"

**macOS (system-wide):**
```bash
sudo security add-trusted-cert -d -r trustRoot \
    -k /Library/Keychains/System.keychain \
    /root/ca/rootca/certs/ca.cert.pem
```

### Step 4: Access Web Server

Open browser: **https://example.pki**

**Expected:**
- 🔒 Green padlock (secure connection)
- No certificate warnings
- Beautiful gradient demo page
- Certificate details displayed

**Test với command line:**
```bash
# curl
curl -v https://example.pki

# OpenSSL
openssl s_client -connect example.pki:443 -servername example.pki

# Verify certificate
openssl verify -CAfile /root/ca/intermediate/certs/ca-chain.cert.pem \
    /root/ca/intermediate/certs/example.pki.cert.pem
```

### Step 5: Demo Certificate Revocation

```bash
# 1. Revoke certificate
sudo ./scripts/revoke-certificate.sh \
    /root/ca/intermediate/certs/example.pki.cert.pem \
    keyCompromise

# 2. Restart server
sudo systemctl restart example-pki-server

# 3. Reload browser
# → See certificate error! ❌ NET::ERR_CERT_REVOKED

# 4. Issue new certificate
sudo ./scripts/issue-certificate.sh server example.pki

# 5. Restart server
sudo systemctl restart example-pki-server

# 6. Reload browser
# → Green padlock returns! ✅
```

---

## 🧪 Test Scenarios

Run automated test scenarios:

```bash
cd tests
sudo ./test-scenarios.sh
```

**Available scenarios:**
1. Complete CA Setup & Verification
2. Certificate Lifecycle Management
3. Certificate Revocation & CRL
4. OCSP Real-time Revocation Checking
5. Multiple Certificate Types
6. Certificate Expiration Monitoring
7. Security Audit
8. Cleanup Demo Certificates

**Run specific scenario:**
```bash
sudo ./test-scenarios.sh 4  # OCSP demo
```

**Run all scenarios:**
```bash
sudo ./test-scenarios.sh 0
```

---

## 📚 Chi tiết Scripts

### setup-ca.sh
Setup complete CA infrastructure:
```bash
cd scripts
sudo ./setup-ca.sh
```

Creates:
- Root CA (offline, 20 years validity)
- Intermediate CA (online, 10 years validity)
- Certificate chain
- CRL (Certificate Revocation List)

### issue-certificate.sh
Issue certificates:
```bash
# Server certificate
sudo ./issue-certificate.sh server example.com

# Client certificate
sudo ./issue-certificate.sh client user@example.com

# Email certificate (S/MIME)
sudo ./issue-certificate.sh email user@example.com
```

### revoke-certificate.sh
Revoke certificates:
```bash
sudo ./revoke-certificate.sh /path/to/cert.pem [reason]

# Reasons: keyCompromise, affiliationChanged, superseded, cessationOfOperation
```

### check-cert-expiry.sh
Monitor certificate expiration:
```bash
# Check specific certificate
sudo ./check-cert-expiry.sh -f /path/to/cert.pem

# Check all certificates in CA
sudo ./check-cert-expiry.sh -a

# Check remote server
./check-cert-expiry.sh -h example.com -p 443

# Custom thresholds
./check-cert-expiry.sh -f cert.pem -w 60 -c 14
```

### setup-ocsp.sh
Setup OCSP responder:
```bash
sudo ./setup-ocsp.sh

# Start OCSP responder
sudo /root/ca/intermediate/ocsp-responder.sh

# Or use systemd
sudo systemctl start ocsp-responder
```

### check-ocsp.sh
Check certificate status via OCSP:
```bash
# Check local certificate
./check-ocsp.sh -f /path/to/cert.pem

# Check remote server
./check-ocsp.sh -h example.com -p 443

# Custom OCSP URL
./check-ocsp.sh -f cert.pem -u http://ocsp.example.com:8888

# Verbose output
./check-ocsp.sh -f cert.pem -v
```

---

## 🔧 System Requirements

- **OS:** Linux/macOS (Ubuntu 20.04+, macOS 10.15+)
- **OpenSSL:** 1.1.1+
- **Python:** 3.6+ (built-in, no installation needed)
- **Bash:** 4.0+
- **Permissions:** sudo/root for CA operations

---

## 🎯 Use Cases

### 1. HTTPS Web Server
```bash
cd examples/web-server
sudo ./setup-example-pki.sh
sudo python3 /tmp/example-pki-web/start_server.py
```
Access: https://example.pki

### 2. Client Certificate Authentication
```bash
sudo ./scripts/issue-certificate.sh client john.doe@example.com
```

### 3. Email Signing (S/MIME)
```bash
sudo ./scripts/issue-certificate.sh email user@example.com
```

### 4. Code Signing
```bash
sudo ./scripts/issue-certificate.sh server developer@example.com
```

---

## 🔒 Security Best Practices

### Implemented:
- ✅ Two-tier CA hierarchy (Root offline)
- ✅ 4096-bit RSA keys
- ✅ SHA-256 signatures
- ✅ Private key permissions (chmod 400)
- ✅ Separate OCSP signing key
- ✅ Certificate expiration monitoring
- ✅ Automated revocation
- ✅ Audit logging

### Recommended for Production:
- 🔐 Store Root CA in HSM (Hardware Security Module)
- 🔐 Multi-person approval (M-of-N key ceremony)
- 🔐 Regular security audits
- 🔐 Encrypted backups (offsite)
- 🔐 Geographic redundancy
- 🔐 Certificate Transparency logging

---

## 🐛 Troubleshooting

### Issue: Browser shows "Not Secure"
**Solution:** Import Root CA certificate (see Step 3 above)

### Issue: Port 443 already in use
```bash
# Find process
sudo lsof -i :443

# Stop Nginx if running
sudo systemctl stop nginx

# Or kill process
sudo fuser -k 443/tcp
```

### Issue: Python server won't start
```bash
# Check Python3
python3 --version

# Check certificate exists
ls -la /root/ca/intermediate/certs/example.pki.cert.pem

# Re-issue certificate
sudo ./scripts/issue-certificate.sh server example.pki
```

### Issue: OCSP not working
```bash
# Check OCSP responder running
ps aux | grep ocsp

# Start OCSP responder
sudo /root/ca/intermediate/ocsp-responder.sh

# Check OCSP manually
./scripts/check-ocsp.sh -f /root/ca/intermediate/certs/example.pki.cert.pem
```

### Issue: Certificate verification failed
```bash
# Verify CA chain
openssl verify -CAfile /root/ca/intermediate/certs/ca-chain.cert.pem \
    /root/ca/intermediate/certs/example.pki.cert.pem

# Check certificate details
openssl x509 -in cert.pem -noout -text
```

**More troubleshooting:** See [docs/05-troubleshooting.md](docs/05-troubleshooting.md)

---

## 📖 Documentation

### Setup Guides
- [Protocol Design](docs/01-protocol-design.md) - PKI architecture
- [CA Setup](docs/02-ca-setup.md) - Detailed setup guide
- [Certificate Management](docs/03-certificate-management.md) - Lifecycle management

### Advanced Topics
- [Best Practices](docs/04-best-practices.md) - Security guidelines
- [OCSP Guide](docs/06-ocsp-guide.md) - OCSP implementation (900+ lines)
- [Certificate Policy](docs/07-certificate-policy.md) - CP/CPS
- [Design Rationale](docs/08-design-rationale.md) - Why decisions
- [Threat Model](docs/09-threat-model.md) - Security analysis
- [Compliance Standards](docs/10-compliance-standards.md) - Standards & regulations

---

## 🎓 Educational Value

Perfect for:
- ✅ Learning PKI concepts
- ✅ Academic presentations
- ✅ Student projects
- ✅ Job interviews
- ✅ Lab environments
- ✅ Security training
- ✅ Proof of concept

**Not for:**
- ❌ Public-facing production (needs WebTrust audit)
- ❌ High-traffic websites (use commercial CA)

**For internal CA:** ✅ Yes, with proper security audit

---

## 🌟 Key Features

### Why This Implementation?

**1. Python HTTPS Server**
- No Nginx installation needed
- 40 lines of clear Python code
- Built-in with Python3
- Perfect for demo/learning

**2. Automated Everything**
- 1-command setup
- Scripted certificate management
- Automated monitoring
- Easy cleanup

**3. Production-Ready**
- RFC-compliant
- Industry best practices
- OCSP support
- Security headers

**4. Well-Documented**
- 10 comprehensive guides
- 8 interactive test scenarios
- Troubleshooting section
- Real-world examples

**5. Educational Focus**
- Clear explanations
- Visual demos
- Browser integration
- Command-line examples

---

## 📊 Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    PKI Architecture                          │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────┐                                                │
│  │Root CA   │ (Offline, 7300 days)                          │
│  │4096-bit  │                                                │
│  └────┬─────┘                                                │
│       │ signs (once)                                         │
│       ▼                                                      │
│  ┌──────────┐         ┌─────────┐                           │
│  │Intermed. │────────>│  OCSP   │ (Port 8888)               │
│  │CA        │  signs  │Responder│                           │
│  │4096-bit  │         └─────────┘                           │
│  └────┬─────┘                                                │
│       │ signs (daily)                                        │
│       ▼                                                      │
│  ┌──────────────────────────┐                                │
│  │   End-Entity Certs       │                                │
│  │ - example.pki (Server)   │                                │
│  │ - Client certs           │                                │
│  │ - Email certs            │                                │
│  └──────────────────────────┘                                │
│               │                                              │
│               │ serves                                       │
│               ▼                                              │
│  ┌─────────────────────────┐                                 │
│  │  Python HTTPS Server    │ (Port 443)                     │
│  │  https://example.pki    │                                │
│  └─────────────────────────┘                                 │
└─────────────────────────────────────────────────────────────┘
```

---

## 📈 Statistics

- **Scripts:** 6 automation scripts
- **Documentation:** 10 comprehensive guides
- **Test Scenarios:** 8 interactive demos
- **Lines of Code:** ~2000+ (scripts + docs)
- **Setup Time:** < 5 minutes
- **Certificate Types:** Server, Client, Email, Code Signing
- **Standards:** RFC 5280, 6960, 6066 compliant

---

## 🤝 Contributing

Contributions welcome! Please:
1. Fork repository
2. Create feature branch
3. Test thoroughly
4. Submit pull request

---

## ⚠️ Security Warning

**This is for educational and internal use only.**

- ✅ Learning PKI
- ✅ Lab environment
- ✅ Internal enterprise CA (with audit)
- ❌ Public-facing production (needs WebTrust)

For production public CA, use:
- Let's Encrypt (free, automated)
- DigiCert, GlobalSign (commercial)

---

## 📞 Support

**Issues:** Check [docs/05-troubleshooting.md](docs/05-troubleshooting.md)

**Questions:** Review documentation in `docs/` directory

**Bugs:** Open GitHub issue

---

## 📜 License

[Specify your license here]

---

## 👨‍💻 Author

**W0rkkd4tt** – Offensive Security Engineer

📧 Email: datnguyenlequoc@2001.com
🔗 GitHub: [github.com/w0rkd4tt](https://github.com/w0rkd4tt)
🛡️ Pentester | Recon Automation | OSWE

---

## 🙏 Acknowledgments

Built with:
- OpenSSL
- Python3
- Bash
- Industry best practices from RFC standards

References:
- RFC 5280 (X.509 PKI)
- RFC 6960 (OCSP)
- RFC 6066 (TLS Extensions)
- CA/Browser Forum Baseline Requirements
- NIST SP 800-57 (Key Management)

---

**Ready to build your own CA?** 🚀

Start with: `cd scripts && sudo ./setup-ca.sh`

Then demo with: `cd examples/web-server && sudo ./setup-example-pki.sh`

**Questions?** Read the docs in `docs/` directory.

---

*Last updated: December 2024*
*Version: 2.0 (Python HTTPS Server)*
