# Tests & Demo Scenarios

Thư mục này chứa các scripts để test và demo các tính năng của CA implementation.

## Available Scripts

### 1. verify-setup.sh

**Mục đích:** Verify CA setup hoàn chỉnh

**Usage:**
```bash
sudo ./verify-setup.sh
```

**Checks:**
- ✓ OpenSSL installation
- ✓ Directory structure
- ✓ Root CA files và permissions
- ✓ Intermediate CA files và permissions
- ✓ Certificate chain verification
- ✓ Database files (index.txt, serial)
- ✓ CRL files
- ✓ Configuration files
- ✓ Security checks (file permissions)
- ✓ Test certificate operations

**Exit codes:**
- `0` - All checks passed
- `1` - One or more checks failed

**Example output:**
```
========================================
  CA Setup Verification
========================================

ℹ Checking OpenSSL...
✓ OpenSSL installed: OpenSSL 3.0.2

ℹ Checking directory structure...
✓ Root CA directory exists
✓ Intermediate CA directory exists

ℹ Checking Root CA files...
✓ Root CA private key exists
✓ Root CA key permissions correct (400)
✓ Root CA certificate exists
✓ Root CA certificate is valid
✓ Root CA is self-signed
✓ Root CA certificate not expired

...

========================================
  Summary
========================================
Passed: 25
Warnings: 0
Failed: 0

✓ CA setup verification: SUCCESS
```

---

### 2. test-scenarios.sh

**Mục đích:** Interactive demo scenarios cho các tính năng chính

**Usage:**
```bash
# Interactive menu
sudo ./test-scenarios.sh

# Run specific scenario
sudo ./test-scenarios.sh [1-8]

# Run all scenarios
sudo ./test-scenarios.sh 0
```

**Available Scenarios:**

#### Scenario 1: Complete CA Setup & Verification
- Setup Root CA và Intermediate CA
- Verify CA setup
- Inspect directory structure
- View certificates
- Verify certificate chain

**Demo points:**
- Two-tier CA hierarchy
- Security permissions
- Self-signed Root CA
- Certificate chain of trust

---

#### Scenario 2: Certificate Lifecycle Management
- Issue server certificate
- View certificate details
- Check expiration
- Verify certificate chain
- Test TLS connection

**Demo points:**
- CSR generation
- Certificate issuance
- X.509 extensions
- Certificate validation

---

#### Scenario 3: Certificate Revocation & CRL
- Issue test certificate
- Verify certificate is valid
- Revoke certificate
- Check certificate in CRL
- Verify validation fails after revocation

**Demo points:**
- Revocation process
- Revocation reasons (keyCompromise, etc.)
- CRL updates
- Certificate verification with CRL

---

#### Scenario 4: OCSP Real-time Revocation Checking
- Setup OCSP responder
- Start OCSP service
- Issue test certificates
- Check OCSP status (GOOD)
- Revoke certificate
- Check OCSP status (REVOKED)
- Compare OCSP vs CRL

**Demo points:**
- Real-time revocation checking
- OCSP response format
- Advantages over CRL
- OCSP responder architecture

---

#### Scenario 5: Multiple Certificate Types
- Issue server certificate
- Issue client certificate
- Compare certificate purposes
- Verify different extensions

**Demo points:**
- Extended Key Usage (serverAuth vs clientAuth)
- Subject Alternative Names
- Different certificate profiles
- Use case scenarios

---

#### Scenario 6: Certificate Expiration Monitoring
- Check all certificates
- Check specific certificate
- Custom warning thresholds
- Automation examples

**Demo points:**
- Proactive monitoring
- Nagios/Zabbix integration
- Cron job automation
- Alert thresholds

---

#### Scenario 7: Security Audit
- Check file permissions
- Verify certificate signatures
- Check key strength
- Audit CA database
- Security recommendations

**Demo points:**
- Security best practices
- Key protection
- Audit logging
- Compliance requirements

---

#### Scenario 8: Cleanup Demo Certificates
- Remove test certificates created during demos
- Regenerate CRL
- Keep CA infrastructure intact

---

## Quick Start

### First Time Setup

```bash
# 1. Run CA setup
cd ../scripts
sudo ./setup-ca.sh

# 2. Verify installation
cd ../tests
sudo ./verify-setup.sh
```

### Demo Walkthrough

**Option 1: Interactive (Recommended for presentations)**
```bash
sudo ./test-scenarios.sh
# Select scenarios one by one from menu
```

**Option 2: Run all scenarios automatically**
```bash
sudo ./test-scenarios.sh 0
```

**Option 3: Run specific scenario**
```bash
sudo ./test-scenarios.sh 4  # OCSP demo
```

---

## Test Scenario Flow

```
┌─────────────────────────────────────────────┐
│  Scenario 1: CA Setup & Verification       │
│  (Foundation - must run first)              │
└─────────────────┬───────────────────────────┘
                  │
    ┌─────────────┼─────────────┐
    │             │             │
    ▼             ▼             ▼
┌─────────┐  ┌─────────┐  ┌─────────┐
│Scenario │  │Scenario │  │Scenario │
│   2     │  │   3     │  │   4     │
│  Cert   │  │  CRL    │  │  OCSP   │
│Lifecycle│  │Revoke   │  │         │
└─────────┘  └─────────┘  └─────────┘
    │             │             │
    └─────────────┼─────────────┘
                  │
    ┌─────────────┼─────────────┐
    │             │             │
    ▼             ▼             ▼
┌─────────┐  ┌─────────┐  ┌─────────┐
│Scenario │  │Scenario │  │Scenario │
│   5     │  │   6     │  │   7     │
│Multiple │  │Monitoring│ │Security │
│ Types   │  │         │  │ Audit   │
└─────────┘  └─────────┘  └─────────┘
```

---

## Expected Output Examples

### Scenario 1: CA Setup
```
═══════════════════════════════════════════════════════════════════
  SCENARIO 1: Complete CA Setup & Verification
═══════════════════════════════════════════════════════════════════

▶ Step 1: Setup Root CA và Intermediate CA
Command: sudo ./setup-ca.sh

Press ENTER to continue...

[+] Creating Root CA...
✓ Root CA private key created
✓ Root CA certificate created

[+] Creating Intermediate CA...
✓ Intermediate CA private key created
✓ Intermediate CA certificate created
✓ Certificate chain created

✓ CA setup completed
```

### Scenario 4: OCSP Demo
```
═══════════════════════════════════════════════════════════════════
  SCENARIO 4: OCSP Real-time Revocation Checking
═══════════════════════════════════════════════════════════════════

▶ Step 6: Check OCSP status again

Checking VALID certificate (should be GOOD):
[✓] OCSP response verified successfully
[✓] Certificate Status: GOOD ✓

Checking REVOKED certificate (should be REVOKED):
[✓] OCSP response verified successfully
[✗] Certificate Status: REVOKED ✗
[✗] Revocation Reason: Key Compromise
[✗] Revocation Time: Dec 15 12:30:00 2024 GMT

✓ OCSP correctly reports certificate as REVOKED
```

---

## Integration with CI/CD

### GitHub Actions Example

```yaml
name: CA Test Suite

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2

      - name: Setup CA
        run: |
          cd scripts
          sudo ./setup-ca.sh

      - name: Verify Setup
        run: |
          cd tests
          sudo ./verify-setup.sh

      - name: Run Test Scenarios
        run: |
          cd tests
          sudo ./test-scenarios.sh 0
```

### Jenkins Pipeline

```groovy
pipeline {
    agent any

    stages {
        stage('Setup CA') {
            steps {
                sh 'cd scripts && sudo ./setup-ca.sh'
            }
        }

        stage('Verify') {
            steps {
                sh 'cd tests && sudo ./verify-setup.sh'
            }
        }

        stage('Test Scenarios') {
            steps {
                sh 'cd tests && sudo ./test-scenarios.sh 0'
            }
        }
    }
}
```

---

## Troubleshooting

### Common Issues

**1. Permission denied**
```bash
# Solution: Run with sudo
sudo ./test-scenarios.sh
```

**2. CA not found**
```bash
# Solution: Run setup first
cd ../scripts
sudo ./setup-ca.sh
cd ../tests
```

**3. OCSP responder not starting**
```bash
# Check if already running
ps aux | grep ocsp

# Kill existing instance
sudo pkill -f "ocsp.*8888"

# Restart
sudo /root/ca/intermediate/ocsp-responder.sh
```

**4. Test certificates already exist**
```bash
# Run cleanup scenario
sudo ./test-scenarios.sh 8
```

---

## Best Practices for Demo

### Preparation
1. Run `verify-setup.sh` before demo
2. Clean up old test certificates
3. Ensure OCSP responder is stopped (fresh start)
4. Prepare terminal with large font for visibility

### During Demo
1. Start with Scenario 1 (foundation)
2. Explain each step before pressing ENTER
3. Point out key security features
4. Show real-world applications
5. Take questions between scenarios

### After Demo
1. Run Scenario 8 to clean up
2. Provide links to documentation
3. Share repository URL

---

## Additional Resources

- [Main README](../README.md) - Project overview
- [Demo Scenario Guide](../DEMO_SCENARIO.md) - Detailed demo script
- [OCSP Guide](../docs/06-ocsp-guide.md) - OCSP deep dive
- [Best Practices](../docs/04-best-practices.md) - Security guidelines
- [Troubleshooting](../docs/05-troubleshooting.md) - Common issues

---

## Metrics & Statistics

**Test Coverage:**
- ✅ CA Setup & Configuration
- ✅ Certificate Issuance
- ✅ Certificate Revocation
- ✅ CRL Management
- ✅ OCSP Protocol
- ✅ Certificate Validation
- ✅ Security Permissions
- ✅ Expiration Monitoring

**Lines of Test Code:** ~500 lines

**Test Execution Time:**
- Single scenario: 2-5 minutes
- All scenarios: 15-20 minutes
- Quick verify: 30 seconds

---

**Last Updated:** December 2024
**Maintainer:** W0rkkd4tt (datnguyenlequoc@2001.com)
