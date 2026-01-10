# CA Implementation - Certificate Authority Demo

Complete PKI (Public Key Infrastructure) implementation with Python HTTPS demo server.

---

## Table of Contents

- [Quick Start](#quick-start)
- [Architecture Diagrams](#architecture-diagrams)
- [Features](#features)
- [Project Structure](#project-structure)
- [Demo: HTTPS Web Server](#demo-https-web-server-with-examplepki)
- [Test Scenarios](#test-scenarios)
- [Scripts Reference](#scripts-reference)
- [System Requirements](#system-requirements)
- [Use Cases](#use-cases)
- [Security Best Practices](#security-best-practices)
- [Troubleshooting](#troubleshooting)
- [Documentation](#documentation)
- [Educational Value](#educational-value)
- [Statistics](#statistics)
- [Contributing](#contributing)
- [Security Warning](#security-warning)
- [License](#license)
- [Author](#author)

---

## Quick Start

```bash
# 1. Setup CA infrastructure
cd scripts
sudo ./setup-ca.sh

# 2. Setup HTTPS web server with example.pki
cd ../examples/web-server
sudo ./setup-example-pki.sh

# 3. Start Python HTTPS server
sudo python3 /tmp/example-pki-web/start_server.py

# 4. Import Root CA into browser
sudo cp /root/ca/rootca/certs/ca.cert.pem ~/Desktop/root-ca.crt
# Chrome: Settings -> Certificates -> Authorities -> Import root-ca.crt

# 5. Access web
# https://example.pki -> Green padlock!
```

**Demo ready!**

---

## Architecture Diagrams

### PKI Hierarchy

```mermaid
graph TB
    subgraph "PKI Trust Hierarchy"
        RootCA["Root CA<br/>4096-bit RSA<br/>20 years validity<br/>OFFLINE"]
        IntermediateCA["Intermediate CA<br/>4096-bit RSA<br/>10 years validity<br/>ONLINE"]

        subgraph "End-Entity Certificates"
            ServerCert["Server Certificates<br/>TLS/SSL - 398 days"]
            ClientCert["Client Certificates<br/>mTLS - 365 days"]
            EmailCert["Email Certificates<br/>S/MIME - 365 days"]
        end

        OCSP["OCSP Responder<br/>Port 8888<br/>Real-time status"]
    end

    RootCA -->|"Signs once"| IntermediateCA
    IntermediateCA -->|"Signs"| ServerCert
    IntermediateCA -->|"Signs"| ClientCert
    IntermediateCA -->|"Signs"| EmailCert
    IntermediateCA -->|"Signs"| OCSP

    style RootCA fill:#ff6b6b,stroke:#333,stroke-width:2px,color:#fff
    style IntermediateCA fill:#4ecdc4,stroke:#333,stroke-width:2px,color:#fff
    style ServerCert fill:#95e1d3,stroke:#333,stroke-width:1px
    style ClientCert fill:#95e1d3,stroke:#333,stroke-width:1px
    style EmailCert fill:#95e1d3,stroke:#333,stroke-width:1px
    style OCSP fill:#f38181,stroke:#333,stroke-width:1px
```

### Certificate Lifecycle

```mermaid
flowchart LR
    subgraph "Certificate Lifecycle"
        A[Request] --> B[Generate Key<br/>2048-bit RSA]
        B --> C[Create CSR]
        C --> D[CA Signs<br/>SHA-256]
        D --> E[Certificate Issued]
        E --> F{In Use}
        F --> G[Monitor Expiry]
        F --> H[Revoke if Needed]
        G --> I[Renew Before Expiry]
        H --> J[Update CRL]
        H --> K[OCSP Status: Revoked]
        I --> A
    end

    style A fill:#a8e6cf,stroke:#333
    style E fill:#88d8b0,stroke:#333
    style H fill:#ff8b94,stroke:#333
    style J fill:#ffaaa5,stroke:#333
    style K fill:#ffaaa5,stroke:#333
```

### Component Interaction Flow

```mermaid
flowchart TB
    subgraph "User Commands"
        CMD1["setup-ca.sh"]
        CMD2["issue-certificate.sh"]
        CMD3["revoke-certificate.sh"]
        CMD4["check-cert-expiry.sh"]
        CMD5["setup-ocsp.sh"]
        CMD6["check-ocsp.sh"]
    end

    subgraph "OpenSSL Operations"
        GENKEY["genrsa<br/>Key Generation"]
        REQ["req<br/>CSR Creation"]
        CA["ca<br/>Certificate Signing"]
        X509["x509<br/>Certificate Info"]
        CRL["crl<br/>Revocation List"]
        OCSPOP["ocsp<br/>Status Check"]
    end

    subgraph "CA Database"
        INDEX["index.txt<br/>Certificate DB"]
        SERIAL["serial<br/>Cert Counter"]
        CRLNUM["crlnumber<br/>CRL Counter"]
    end

    subgraph "Output"
        CERTS["Certificates<br/>.cert.pem"]
        KEYS["Private Keys<br/>.key.pem"]
        CRLS["CRL Files<br/>.crl.pem"]
        OCSPOUT["OCSP Response"]
    end

    CMD1 --> GENKEY
    CMD1 --> REQ
    CMD1 --> CA
    CMD2 --> GENKEY
    CMD2 --> REQ
    CMD2 --> CA
    CMD3 --> CA
    CMD3 --> CRL
    CMD4 --> X509
    CMD5 --> GENKEY
    CMD5 --> REQ
    CMD6 --> OCSPOP

    CA --> INDEX
    CA --> SERIAL
    CRL --> CRLNUM

    CA --> CERTS
    GENKEY --> KEYS
    CRL --> CRLS
    OCSPOP --> OCSPOUT

    style CMD1 fill:#74b9ff,stroke:#333
    style CMD2 fill:#74b9ff,stroke:#333
    style CMD3 fill:#74b9ff,stroke:#333
    style CMD4 fill:#74b9ff,stroke:#333
    style CMD5 fill:#74b9ff,stroke:#333
    style CMD6 fill:#74b9ff,stroke:#333
```

### HTTPS Demo Server Architecture

```mermaid
flowchart TB
    subgraph "Setup Process"
        SETUP["setup-example-pki.sh"]
        HOSTS["Add to /etc/hosts<br/>127.0.0.1 example.pki"]
        ISSUE["Issue Certificate<br/>example.pki"]
        CREATE["Create Python Server<br/>start_server.py"]
        HTML["Generate HTML Page"]
    end

    subgraph "Runtime"
        SERVER["Python HTTPS Server<br/>Port 443"]
        CERT["Certificate<br/>example.pki.cert.pem"]
        KEY["Private Key<br/>example.pki.key.pem"]
    end

    subgraph "Client"
        BROWSER["Web Browser"]
        TRUST["Root CA Imported"]
    end

    SETUP --> HOSTS
    HOSTS --> ISSUE
    ISSUE --> CREATE
    CREATE --> HTML
    CREATE --> SERVER

    CERT --> SERVER
    KEY --> SERVER

    BROWSER -->|"HTTPS Request"| SERVER
    SERVER -->|"TLS 1.2/1.3"| BROWSER
    TRUST -->|"Validates Chain"| BROWSER

    style SETUP fill:#fd79a8,stroke:#333
    style SERVER fill:#00b894,stroke:#333,color:#fff
    style BROWSER fill:#0984e3,stroke:#333,color:#fff
```

### Certificate Verification Flow

```mermaid
sequenceDiagram
    participant Client as Web Browser
    participant Server as HTTPS Server
    participant OCSP as OCSP Responder
    participant CA as CA Database

    Client->>Server: TLS Handshake Request
    Server->>Client: Server Certificate + Chain

    alt OCSP Checking
        Client->>OCSP: Certificate Status Query
        OCSP->>CA: Check index.txt
        CA->>OCSP: Status (Valid/Revoked)
        OCSP->>Client: OCSP Response
    end

    alt Certificate Valid
        Client->>Server: Complete Handshake
        Server->>Client: Encrypted Connection
        Note over Client,Server: Green Padlock
    else Certificate Revoked
        Client->>Client: Reject Connection
        Note over Client: Security Warning
    end
```

### Revocation Process

```mermaid
flowchart LR
    subgraph "Revocation Trigger"
        COMP["Key Compromise"]
        CHANGE["Affiliation Changed"]
        SUPER["Superseded"]
        CEASE["Cessation"]
    end

    subgraph "Revocation Process"
        REVOKE["revoke-certificate.sh"]
        UPDATE["Update index.txt"]
        GENCRL["Generate CRL"]
        NOTIFY["Update OCSP"]
    end

    subgraph "Verification"
        CRL["CRL Check<br/>Periodic Download"]
        OCSPCHECK["OCSP Check<br/>Real-time Query"]
    end

    subgraph "Result"
        BLOCK["Connection Blocked"]
        WARN["Security Warning"]
    end

    COMP --> REVOKE
    CHANGE --> REVOKE
    SUPER --> REVOKE
    CEASE --> REVOKE

    REVOKE --> UPDATE
    UPDATE --> GENCRL
    UPDATE --> NOTIFY

    GENCRL --> CRL
    NOTIFY --> OCSPCHECK

    CRL --> BLOCK
    OCSPCHECK --> BLOCK
    BLOCK --> WARN

    style COMP fill:#e74c3c,stroke:#333,color:#fff
    style BLOCK fill:#e74c3c,stroke:#333,color:#fff
```

### File System Structure

```mermaid
graph TB
    subgraph "/root/ca/"
        subgraph "rootca/"
            RC_PRIV["private/<br/>ca.key.pem"]
            RC_CERT["certs/<br/>ca.cert.pem"]
            RC_INDEX["index.txt"]
            RC_CONF["openssl.cnf"]
        end

        subgraph "intermediate/"
            INT_PRIV["private/<br/>intermediate.key.pem<br/>ocsp.key.pem<br/>*.key.pem"]
            INT_CERT["certs/<br/>intermediate.cert.pem<br/>ca-chain.cert.pem<br/>ocsp.cert.pem<br/>*.cert.pem"]
            INT_CRL["crl/<br/>intermediate.crl.pem<br/>intermediate.crl"]
            INT_INDEX["index.txt"]
            INT_CONF["openssl.cnf<br/>ocsp.cnf"]
            INT_SCRIPTS["ocsp-responder.sh<br/>ocsp-stop.sh"]
        end
    end

    RC_PRIV -->|"Signs"| INT_CERT
    INT_PRIV -->|"Signs"| INT_CERT

    style RC_PRIV fill:#e74c3c,stroke:#333,color:#fff
    style INT_PRIV fill:#f39c12,stroke:#333
```

---

## Features

### PKI Infrastructure
- Two-tier CA hierarchy (Root CA + Intermediate CA)
- Automated certificate issuance
- Certificate revocation (CRL)
- OCSP (Online Certificate Status Protocol)
- Certificate expiration monitoring

### Web Server Demo
- Python HTTPS server (no Nginx needed!)
- Domain: `example.pki` (local)
- TLS 1.2/1.3 support
- Demo page with certificate details
- Certificate revocation demo

---

## Project Structure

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

## Demo: HTTPS Web Server with example.pki

### Step 1: Setup

```bash
cd examples/web-server
sudo ./setup-example-pki.sh
```

Script automatically:
1. Checks Python3 (built-in, no install needed!)
2. Adds `example.pki` to `/etc/hosts`
3. Issues certificate for domain
4. Creates Python HTTPS server
5. Generates HTML demo page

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

**Or use systemd service:**
```bash
sudo systemctl start example-pki-server
sudo systemctl status example-pki-server
```

### Step 3: Import Root CA into Browser

**Chrome/Chromium:**
```bash
sudo cp /root/ca/rootca/certs/ca.cert.pem ~/Desktop/root-ca.crt
```
- Settings -> Privacy and Security -> Security
- Manage certificates -> Authorities -> Import
- Select `root-ca.crt`
- Check "Trust this certificate for identifying websites"

**Firefox:**
- Settings -> Privacy & Security -> Certificates
- View Certificates -> Authorities -> Import
- Select `root-ca.crt`
- Check "Trust this CA to identify websites"

**macOS (system-wide):**
```bash
sudo security add-trusted-cert -d -r trustRoot \
    -k /Library/Keychains/System.keychain \
    /root/ca/rootca/certs/ca.cert.pem
```

### Step 4: Access Web Server

Open browser: **https://example.pki**

**Expected:**
- Green padlock (secure connection)
- No certificate warnings
- Gradient demo page
- Certificate details displayed

**Test with command line:**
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
# -> See certificate error! NET::ERR_CERT_REVOKED

# 4. Issue new certificate
sudo ./scripts/issue-certificate.sh server example.pki

# 5. Restart server
sudo systemctl restart example-pki-server

# 6. Reload browser
# -> Green padlock returns!
```

---

## Test Scenarios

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

## Scripts Reference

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

## System Requirements

- **OS:** Linux/macOS (Ubuntu 20.04+, macOS 10.15+)
- **OpenSSL:** 1.1.1+
- **Python:** 3.6+ (built-in, no installation needed)
- **Bash:** 4.0+
- **Permissions:** sudo/root for CA operations

---

## Use Cases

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

## Security Best Practices

### Implemented:
- Two-tier CA hierarchy (Root offline)
- 4096-bit RSA keys
- SHA-256 signatures
- Private key permissions (chmod 400)
- Separate OCSP signing key
- Certificate expiration monitoring
- Automated revocation
- Audit logging

### Recommended for Production:
- Store Root CA in HSM (Hardware Security Module)
- Multi-person approval (M-of-N key ceremony)
- Regular security audits
- Encrypted backups (offsite)
- Geographic redundancy
- Certificate Transparency logging

---

## Troubleshooting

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

## Documentation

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

## Educational Value

Perfect for:
- Learning PKI concepts
- Academic presentations
- Student projects
- Job interviews
- Lab environments
- Security training
- Proof of concept

**Not for:**
- Public-facing production (needs WebTrust audit)
- High-traffic websites (use commercial CA)

**For internal CA:** Yes, with proper security audit

---

## Key Features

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

## Statistics

- **Scripts:** 6 automation scripts
- **Documentation:** 10 comprehensive guides
- **Test Scenarios:** 8 interactive demos
- **Lines of Code:** ~2000+ (scripts + docs)
- **Setup Time:** < 5 minutes
- **Certificate Types:** Server, Client, Email, Code Signing
- **Standards:** RFC 5280, 6960, 6066 compliant

---

## Contributing

Contributions welcome! Please:
1. Fork repository
2. Create feature branch
3. Test thoroughly
4. Submit pull request

---

## Security Warning

**This is for educational and internal use only.**

- Learning PKI - OK
- Lab environment - OK
- Internal enterprise CA (with audit) - OK
- Public-facing production (needs WebTrust) - NOT RECOMMENDED

For production public CA, use:
- Let's Encrypt (free, automated)
- DigiCert, GlobalSign (commercial)

---

## Support

**Issues:** Check [docs/05-troubleshooting.md](docs/05-troubleshooting.md)

**Questions:** Review documentation in `docs/` directory

**Bugs:** Open GitHub issue

---

## License

[Specify your license here]

---

## Author

**W0rkkd4tt** - Offensive Security Engineer

Email: datnguyenlequoc@2001.com
GitHub: [github.com/w0rkd4tt](https://github.com/w0rkd4tt)
Pentester | Recon Automation | OSWE

---

## Acknowledgments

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

**Ready to build your own CA?**

Start with: `cd scripts && sudo ./setup-ca.sh`

Then demo with: `cd examples/web-server && sudo ./setup-example-pki.sh`

**Questions?** Read the docs in `docs/` directory.

---

*Last updated: January 2025*
*Version: 2.0 (Python HTTPS Server)*
