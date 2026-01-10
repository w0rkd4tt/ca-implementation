# CA Implementation - Test Scenarios Guide

Tài liệu hướng dẫn thực thi các test scenarios và mô tả output mong đợi.

**Target Domain:** `example.pki`
**Default Passphrase:** `P@ssw0rd!@#123`

---

## Cách chạy Test Scenarios

```bash
# Chạy interactive menu
sudo tests/test-scenarios.sh

# Chạy scenario cụ thể
sudo tests/test-scenarios.sh [1-8]

# Chạy tất cả scenarios (1-7)
sudo tests/test-scenarios.sh 0
```

---

## Giải thích ý nghĩa Output

Trước khi đi vào chi tiết từng scenario, đây là bảng giải thích các thuật ngữ quan trọng trong output:

### Thuật ngữ Certificate

| Thuật ngữ | Ý nghĩa |
|-----------|---------|
| **Subject** | Định danh của chủ sở hữu certificate (CN=Common Name, O=Organization, C=Country) |
| **Issuer** | Định danh của CA đã ký certificate |
| **Serial Number** | Số định danh duy nhất của certificate trong CA |
| **Validity** | Thời gian hiệu lực (Not Before → Not After) |
| **CA:TRUE/FALSE** | TRUE = đây là CA certificate, FALSE = end-entity certificate |
| **Key Usage** | Mục đích sử dụng key (digitalSignature, keyCertSign, cRLSign...) |
| **Extended Key Usage** | Mục đích cụ thể (serverAuth, clientAuth, emailProtection) |
| **SAN (Subject Alternative Name)** | Danh sách domain/IP được phép sử dụng certificate |

### Trạng thái Certificate

| Trạng thái | Ý nghĩa |
|------------|---------|
| **V (Valid)** | Certificate đang hợp lệ |
| **R (Revoked)** | Certificate đã bị thu hồi |
| **E (Expired)** | Certificate đã hết hạn |
| **OK** | Xác minh thành công |
| **GOOD** | OCSP: Certificate hợp lệ |
| **REVOKED** | OCSP: Certificate đã bị thu hồi |

### Quyền truy cập (Permissions)

| Permission | Ý nghĩa |
|------------|---------|
| **400** | Chỉ owner đọc được (r--------) - dùng cho private key |
| **700** | Chỉ owner đọc/ghi/thực thi (drwx------) - dùng cho thư mục private |
| **444** | Tất cả đọc được (r--r--r--) - dùng cho certificate public |

---

## Scenario 1: Complete CA Setup & Verification

### Mục đích
Thiết lập và xác minh cấu trúc CA hoàn chỉnh (Root CA + Intermediate CA).

### Các bước thực thi

#### Step 1: Setup Root CA và Intermediate CA
```bash
sudo scripts/setup-ca.sh
```

**Output mong đợi:**
```
========================================
  CA Setup Script
========================================

[INFO] Checking OpenSSL version...
[INFO] OpenSSL version: 3.x.x
[INFO] Configuring CA settings...
Country (2 letters) [VN]:
State/Province [Hanoi]:
Locality/City [Hanoi]:
Organization Name [Example Organization]:
Root CA Common Name [Example Root CA]:
Intermediate CA Common Name [Example Intermediate CA]:
Email Address [ca@example.com]:
[INFO] Configuration complete.
[INFO] Creating directory structure...
[INFO] Directory structure created at /root/ca
[INFO] Creating Root CA configuration file...
[INFO] Root CA configuration created
[INFO] Creating Intermediate CA configuration file...
[INFO] Intermediate CA configuration created
[INFO] Creating Root CA...
[INFO] Generating Root CA private key (4096-bit RSA)...
[WARN] Default passphrase: P@ssw0rd!@#123
Enter passphrase for Root CA private key [P@ssw0rd!@#123]:
Verify passphrase for Root CA private key [P@ssw0rd!@#123]:
[INFO] Creating Root CA certificate (20 years validity)...
[INFO] Root CA created successfully
[INFO] Root CA Certificate Information:
        Subject: C = VN, ST = Hanoi, L = Hanoi, O = Example Organization, ...
[INFO] Creating Intermediate CA...
[INFO] Generating Intermediate CA private key (4096-bit RSA)...
...
[INFO] Verifying certificate chain...
/root/ca/intermediate/certs/intermediate.cert.pem: OK
[INFO] Certificate chain verification: SUCCESS
[INFO] Creating certificate chain file...
[INFO] Generating initial CRLs...
[INFO] CRLs generated successfully
[INFO] ========================================
[INFO] CA Setup Complete!
[INFO] ========================================

Root CA:
  Location: /root/ca/rootca
  Certificate: /root/ca/rootca/certs/ca.cert.pem
  Private Key: /root/ca/rootca/private/ca.key.pem

Intermediate CA:
  Location: /root/ca/intermediate
  Certificate: /root/ca/intermediate/certs/intermediate.cert.pem
  Private Key: /root/ca/intermediate/private/intermediate.key.pem
  Chain: /root/ca/intermediate/certs/ca-chain.cert.pem

Default Passphrase: P@ssw0rd!@#123
```

**Giải thích output:**
- `[INFO]` - Thông báo thông tin bình thường
- `[WARN]` - Cảnh báo (không phải lỗi, chỉ lưu ý)
- `4096-bit RSA` - Độ dài khóa RSA, 4096 bit là tiêu chuẩn bảo mật cao cho CA
- `20 years validity` - Root CA có thời hạn 20 năm (7300 ngày)
- `Certificate chain verification: SUCCESS` - Intermediate CA được Root CA ký thành công
- `ca-chain.cert.pem` - File chứa chuỗi certificate (Intermediate + Root) để client xác minh

#### Step 2: Verify CA setup
```bash
sudo tests/verify-setup.sh
```

**Output mong đợi:**
```
========================================
  CA Setup Verification
========================================

ℹ Checking OpenSSL...
✓ OpenSSL installed: 3.x.x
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
ℹ Checking Intermediate CA files...
✓ Intermediate CA private key exists
✓ Intermediate CA key permissions correct (400)
✓ Intermediate CA certificate exists
✓ Intermediate CA certificate is valid
✓ Intermediate CA certificate not expired
ℹ Verifying certificate chain...
✓ Certificate chain file exists
✓ Certificate chain verification: SUCCESS
ℹ Checking database files...
✓ Root CA database exists
✓ Intermediate CA database exists
✓ Root CA serial file exists
✓ Intermediate CA serial file exists
ℹ Checking CRL files...
✓ Intermediate CA CRL exists
✓ CRL is valid
ℹ CRL valid until: Feb  9 xx:xx:xx 2026 GMT
ℹ Checking configuration files...
✓ Root CA config exists
✓ Intermediate CA config exists
ℹ Performing security checks...
✓ Root CA private directory permissions correct (700)
✓ Intermediate CA private directory permissions correct (700)
ℹ Testing certificate operations...
✓ Can generate private keys
✓ Can generate CSRs

========================================
  Summary
========================================
Passed: 24
Warnings: 0
Failed: 0

✓ CA setup verification: SUCCESS

Your CA is ready to use!

Next steps:
  - Issue certificates: ./scripts/issue-certificate.sh
  - Read documentation: docs/
  - Check examples: examples/
```

**Giải thích output:**
- `✓` (màu xanh) - Kiểm tra thành công
- `✗` (màu đỏ) - Kiểm tra thất bại
- `⚠` (màu vàng) - Cảnh báo
- `ℹ` (màu xanh dương) - Thông tin
- `permissions correct (400)` - Private key chỉ có quyền đọc bởi owner
- `permissions correct (700)` - Thư mục private chỉ có quyền truy cập bởi owner
- `Root CA is self-signed` - Root CA tự ký chính nó (đặc điểm của Root CA)
- `Can generate CSRs` - Có thể tạo Certificate Signing Request

#### Step 3: Inspect CA directory structure
```bash
tree -L 3 /root/ca
```

**Output mong đợi:**
```
/root/ca
├── intermediate
│   ├── certs
│   │   ├── ca-chain.cert.pem
│   │   └── intermediate.cert.pem
│   ├── crl
│   │   └── intermediate.crl.pem
│   ├── csr
│   ├── index.txt
│   ├── newcerts
│   ├── openssl.cnf
│   ├── private
│   │   └── intermediate.key.pem
│   └── serial
└── rootca
    ├── certs
    │   └── ca.cert.pem
    ├── crl
    │   └── ca.crl.pem
    ├── crlnumber
    ├── index.txt
    ├── newcerts
    ├── openssl.cnf
    ├── private
    │   └── ca.key.pem
    └── serial
```

**Giải thích cấu trúc thư mục:**

| Thư mục/File | Mục đích |
|--------------|----------|
| `certs/` | Chứa certificate công khai |
| `private/` | Chứa private key (bảo mật cao) |
| `crl/` | Chứa Certificate Revocation List |
| `csr/` | Chứa Certificate Signing Request |
| `newcerts/` | Lưu trữ certificate đã ký (theo serial number) |
| `index.txt` | Database theo dõi certificate đã cấp |
| `serial` | Serial number tiếp theo sẽ được sử dụng |
| `openssl.cnf` | File cấu hình OpenSSL cho CA |
| `ca-chain.cert.pem` | Chuỗi certificate (Intermediate + Root) |

#### Step 4: View Root CA certificate
```bash
openssl x509 -in /root/ca/rootca/certs/ca.cert.pem -noout -text | head -40
```

**Output mong đợi:**
```
Certificate:
    Data:
        Version: 3 (0x2)
        Serial Number:
            xx:xx:xx:xx:xx:xx:xx:xx
        Signature Algorithm: sha256WithRSAEncryption
        Issuer: C = VN, ST = Hanoi, L = Hanoi, O = Example Organization,
                OU = Example Organization Root CA, CN = Example Root CA
        Validity
            Not Before: Jan 10 xx:xx:xx 2026 GMT
            Not After : Jan  6 xx:xx:xx 2046 GMT
        Subject: C = VN, ST = Hanoi, L = Hanoi, O = Example Organization,
                 OU = Example Organization Root CA, CN = Example Root CA
        Subject Public Key Info:
            Public Key Algorithm: rsaEncryption
                Public-Key: (4096 bit)
        X509v3 extensions:
            X509v3 Subject Key Identifier: ...
            X509v3 Authority Key Identifier: ...
            X509v3 Basic Constraints: critical
                CA:TRUE
            X509v3 Key Usage: critical
                Digital Signature, Certificate Sign, CRL Sign
```

**Giải thích các trường quan trọng:**

| Trường | Giá trị | Ý nghĩa |
|--------|---------|---------|
| `Version: 3 (0x2)` | X.509 v3 | Phiên bản certificate hiện đại, hỗ trợ extensions |
| `Signature Algorithm` | sha256WithRSAEncryption | Thuật toán ký (SHA-256 + RSA) |
| `Issuer` = `Subject` | Giống nhau | Root CA tự ký (self-signed) |
| `Not After: 2046` | 20 năm | Thời hạn Root CA |
| `Public-Key: (4096 bit)` | 4096 bit | Độ dài khóa bảo mật cao |
| `CA:TRUE` | Đây là CA | Certificate này có thể ký certificate khác |
| `keyCertSign` | Key Usage | Được phép ký certificate |
| `cRLSign` | Key Usage | Được phép ký CRL |

#### Step 5: Verify certificate chain
```bash
openssl verify -CAfile /root/ca/rootca/certs/ca.cert.pem \
    /root/ca/intermediate/certs/intermediate.cert.pem
```

**Output mong đợi:**
```
/root/ca/intermediate/certs/intermediate.cert.pem: OK
```

**Giải thích:** `OK` nghĩa là:
1. Chữ ký trên Intermediate certificate hợp lệ
2. Intermediate được ký bởi Root CA (trong `-CAfile`)
3. Chuỗi tin cậy (trust chain) hoàn chỉnh

---

## Scenario 2: Certificate Lifecycle Management

### Mục đích
Quản lý vòng đời certificate: issue, view, verify.

### Các bước thực thi

#### Step 1: Issue server certificate
```bash
sudo scripts/issue-certificate.sh server example.pki
```

**Output mong đợi:**
```
[INFO] Generating certificate for: example.pki
[INFO] Type: server
[INFO] Validity: 398 days
[INFO] Generating private key (2048-bit RSA)...
[INFO] Creating Certificate Signing Request...
Country (2 letters) [VN]:
State/Province [Hanoi]:
Locality/City [Hanoi]:
Organization []:
Organizational Unit []:
Email Address []:
[INFO] Certificate Signing Request created
[INFO] CSR Details:
        Subject: CN = example.pki, C = VN, ST = Hanoi, L = Hanoi
[INFO] Signing certificate with Intermediate CA...
[WARN] You will be prompted for Intermediate CA passphrase
Using configuration from /tmp/tmp.xxxxx
Enter pass phrase for /root/ca/intermediate/private/intermediate.key.pem:
Check that the request matches the signature
Signature ok
...
[INFO] Verifying certificate...
/root/ca/intermediate/certs/example.pki.cert.pem: OK
[INFO] Certificate verification: SUCCESS
[INFO] Certificate bundle created: /root/ca/intermediate/certs/example.pki.bundle.pem
[INFO] Certificate issued successfully!

========================================
Certificate Information
========================================
        Subject: CN = example.pki, C = VN, ST = Hanoi, L = Hanoi
            Not Before: Jan 10 xx:xx:xx 2026 GMT
            Not After : Feb 12 xx:xx:xx 2027 GMT
            DNS:example.pki

========================================
Files Generated
========================================
Private Key:       /root/ca/intermediate/private/example.pki.key.pem
CSR:               /root/ca/intermediate/csr/example.pki.csr.pem
Certificate:       /root/ca/intermediate/certs/example.pki.cert.pem
Bundle (cert+chain): /root/ca/intermediate/certs/example.pki.bundle.pem
```

**Giải thích output:**
- `Type: server` - Loại certificate cho web server (HTTPS)
- `Validity: 398 days` - Thời hạn theo CA/Browser Forum (max 398 ngày cho server cert)
- `2048-bit RSA` - Độ dài khóa cho end-entity certificate (đủ bảo mật)
- `CSR (Certificate Signing Request)` - Yêu cầu ký certificate, chứa public key và thông tin subject
- `Signature ok` - CA xác nhận CSR hợp lệ
- `bundle.pem` - File chứa certificate + intermediate cert, dùng để cấu hình web server

**QUAN TRỌNG: Khi cấu hình web server, luôn sử dụng file `.bundle.pem`:**
```bash
# File cần dùng cho web server:
CERT_FILE="/root/ca/intermediate/certs/example.pki.bundle.pem"
KEY_FILE="/root/ca/intermediate/private/example.pki.key.pem"

# KHÔNG dùng .cert.pem vì thiếu intermediate certificate chain!
```

#### Step 2: View certificate details
```bash
openssl x509 -in /root/ca/intermediate/certs/example.pki.cert.pem -noout -text
```

**Output mong đợi:**
```
Certificate:
    Data:
        Version: 3 (0x2)
        Serial Number: 4096 (0x1000)
        Signature Algorithm: sha256WithRSAEncryption
        Issuer: C = VN, ST = Hanoi, O = Example Organization,
                CN = Example Intermediate CA
        Validity
            Not Before: Jan 10 xx:xx:xx 2026 GMT
            Not After : Feb 12 xx:xx:xx 2027 GMT
        Subject: CN = example.pki, C = VN, ST = Hanoi, L = Hanoi
        X509v3 extensions:
            X509v3 Basic Constraints:
                CA:FALSE
            Netscape Cert Type:
                SSL Server
            X509v3 Key Usage: critical
                Digital Signature, Key Encipherment
            X509v3 Extended Key Usage:
                TLS Web Server Authentication
            X509v3 Subject Alternative Name:
                DNS:example.pki
```

**Giải thích các extensions quan trọng:**

| Extension | Giá trị | Ý nghĩa |
|-----------|---------|---------|
| `CA:FALSE` | Không phải CA | Đây là end-entity certificate, không thể ký cert khác |
| `SSL Server` | Netscape Cert Type | Dùng cho SSL/TLS server |
| `Digital Signature` | Key Usage | Dùng để tạo chữ ký số |
| `Key Encipherment` | Key Usage | Dùng để mã hóa key (trong TLS handshake) |
| `TLS Web Server Authentication` | Extended Key Usage | Xác thực server trong HTTPS |
| `DNS:example.pki` | SAN | Domain được phép sử dụng certificate |

**Tại sao `CA:FALSE` quan trọng?**
- Ngăn certificate bị lạm dụng để ký certificate khác
- Browser sẽ từ chối nếu server cert có `CA:TRUE`

#### Step 3: Check certificate expiration
```bash
sudo scripts/check-cert-expiry.sh -f /root/ca/intermediate/certs/example.pki.cert.pem
```

**Output mong đợi:**
```
Certificate Expiration Check
========================================
File: /root/ca/intermediate/certs/example.pki.cert.pem
Subject: CN = example.pki
Issuer: CN = Example Intermediate CA
Not Before: Jan 10 xx:xx:xx 2026 GMT
Not After: Feb 12 xx:xx:xx 2027 GMT
Days until expiration: 398
Status: [OK] Certificate is valid
```

#### Step 4: Verify certificate chain
```bash
openssl verify -CAfile /root/ca/intermediate/certs/ca-chain.cert.pem \
    /root/ca/intermediate/certs/example.pki.cert.pem
```

**Output mong đợi:**
```
/root/ca/intermediate/certs/example.pki.cert.pem: OK
```

---

## Scenario 3: Certificate Revocation & CRL

### Mục đích
Demo quy trình thu hồi certificate và Certificate Revocation List (CRL).

**CRL là gì?**
- Certificate Revocation List (CRL) là danh sách các certificate đã bị thu hồi
- CA phát hành CRL định kỳ (thường 30 ngày)
- Client download CRL và kiểm tra certificate có trong danh sách không

**Lưu ý về domain:**
- `example.pki` là domain được self-host để demo impact thực tế
- Scenario này revoke certificate của `example.pki` để bạn có thể verify trực tiếp trên browser
- Sau khi revoke, truy cập `https://example.pki` sẽ hiển thị lỗi SSL (nếu OCSP enabled)

### Các bước thực thi

#### Step 1: Đảm bảo certificate example.pki đã được tạo
```bash
# Certificate này đã được tạo ở Scenario 2
# Nếu chưa có, tạo mới:
sudo scripts/issue-certificate.sh server example.pki
```

**Output mong đợi:** (tương tự Scenario 2 Step 1)

#### Step 2: Verify certificate is VALID (trước khi revoke)
```bash
openssl verify -CAfile /root/ca/intermediate/certs/ca-chain.cert.pem \
    /root/ca/intermediate/certs/example.pki.cert.pem
```

**Output mong đợi:**
```
/root/ca/intermediate/certs/example.pki.cert.pem: OK
```

**Verify trên browser:**
1. Mở `https://example.pki`
2. Browser hiển thị biểu tượng khóa xanh (secure)
3. Click vào khóa → View Certificate để xem chi tiết

#### Step 3: Check certificate NOT in CRL
```bash
SERIAL=$(openssl x509 -in /root/ca/intermediate/certs/example.pki.cert.pem \
    -noout -serial | cut -d= -f2)
echo "Certificate Serial: $SERIAL"

openssl crl -in /root/ca/intermediate/crl/intermediate.crl.pem -noout -text | grep "$SERIAL"
```

**Output mong đợi:**
```
Certificate Serial: 1000
(không có output từ grep - certificate chưa bị revoke)
```

#### Step 4: Revoke certificate
```bash
sudo scripts/revoke-certificate.sh \
    /root/ca/intermediate/certs/example.pki.cert.pem keyCompromise
```

**Output mong đợi:**
```
[INFO] Revoking certificate: /root/ca/intermediate/certs/example.pki.cert.pem
[INFO] Reason: keyCompromise
[INFO] Certificate details:
        Subject: CN = example.pki
        Serial: 1000
Enter pass phrase for /root/ca/intermediate/private/intermediate.key.pem:
Revoking Certificate 1000.
Data Base Updated
[INFO] Generating new CRL...
[INFO] Certificate revoked successfully!
[INFO] New CRL: /root/ca/intermediate/crl/intermediate.crl.pem
```

**Giải thích revocation reasons:**

| Reason | Mã | Khi nào sử dụng |
|--------|-----|-----------------|
| `keyCompromise` | 1 | Private key bị lộ hoặc bị đánh cắp |
| `caCompromise` | 2 | CA bị xâm nhập |
| `affiliationChanged` | 3 | Thay đổi tổ chức/chủ sở hữu |
| `superseded` | 4 | Certificate được thay thế bằng cert mới |
| `cessationOfOperation` | 5 | Ngừng hoạt động |
| `certificateHold` | 6 | Tạm đình chỉ (có thể khôi phục) |
| `removeFromCRL` | 8 | Gỡ khỏi CRL (chỉ dùng với certificateHold) |
| `unspecified` | 0 | Không xác định |

#### Step 5: Verify certificate is in CRL
```bash
openssl crl -in /root/ca/intermediate/crl/intermediate.crl.pem -noout -text | \
    grep -A 5 "Serial Number: 1000"
```

**Output mong đợi:**
```
    Serial Number: 1000
        Revocation Date: Jan 10 xx:xx:xx 2026 GMT
        CRL entry extensions:
            X509v3 CRL Reason Code:
                Key Compromise
```

#### Step 6: Verify certificate validation FAILS
```bash
openssl verify -crl_check \
    -CAfile /root/ca/intermediate/certs/ca-chain.cert.pem \
    -CRLfile /root/ca/intermediate/crl/intermediate.crl.pem \
    /root/ca/intermediate/certs/example.pki.cert.pem
```

**Output mong đợi:**
```
CN = example.pki
error 23 at 0 depth lookup: certificate revoked
error /root/ca/intermediate/certs/example.pki.cert.pem: verification failed
```

**Giải thích error codes:**
- `error 23` - X509_V_ERR_CERT_REVOKED: Certificate đã bị thu hồi
- `at 0 depth lookup` - Lỗi ở certificate cuối (end-entity), không phải CA
- `verification failed` - Xác minh thất bại (expected sau khi revoke)

#### Step 7: View CRL details
```bash
openssl crl -in /root/ca/intermediate/crl/intermediate.crl.pem -noout -text | head -30
```

**Output mong đợi:**
```
Certificate Revocation List (CRL):
        Version 2 (0x1)
        Signature Algorithm: sha256WithRSAEncryption
        Issuer: C = VN, ST = Hanoi, O = Example Organization,
                CN = Example Intermediate CA
        Last Update: Jan 10 xx:xx:xx 2026 GMT
        Next Update: Feb  9 xx:xx:xx 2026 GMT
        CRL extensions:
            X509v3 Authority Key Identifier: ...
            X509v3 CRL Number: 1
Revoked Certificates:
    Serial Number: 1000
        Revocation Date: Jan 10 xx:xx:xx 2026 GMT
        CRL entry extensions:
            X509v3 CRL Reason Code:
                Key Compromise
```

**Giải thích cấu trúc CRL:**
- `Version 2 (0x1)` - CRL version 2, hỗ trợ extensions
- `Last Update` - Thời điểm CRL được tạo
- `Next Update` - Thời điểm CRL hết hạn (cần tạo CRL mới)
- `CRL Number` - Số thứ tự CRL (tăng dần mỗi lần update)
- `Revoked Certificates` - Danh sách certificate bị thu hồi
- `Serial Number: 1000` - Serial của cert `example.pki` bị revoke
- `Revocation Date` - Thời điểm cert bị revoke

---

### Verify Revocation trên Browser

Sau khi thực hiện các bước trên, certificate `example.pki` đã bị revoke. Bạn có thể verify trực tiếp trên browser:

```bash
# 1. Certificate đã bị revoke ở Step 4
# Restart web server để client nhận thấy thay đổi
sudo systemctl restart example-pki-server
# Hoặc restart Python server thủ công

# 2. Mở browser và truy cập https://example.pki
# Browser sẽ hiển thị lỗi SSL/Certificate Revoked (nếu OCSP được enable)

# 3. Để khôi phục website, issue certificate mới:
sudo scripts/issue-certificate.sh server example.pki

# 4. Cập nhật bundle file cho web server (tự động được tạo bởi script)
# File bundle: /root/ca/intermediate/certs/example.pki.bundle.pem

# 5. Restart web server lại
sudo systemctl restart example-pki-server

# 6. Truy cập lại https://example.pki - website hoạt động bình thường
```

**Impact thực tế khi revoke `example.pki`:**
1. Website `https://example.pki` ngừng hoạt động (nếu browser check OCSP/CRL)
2. Browser hiển thị cảnh báo "Certificate has been revoked"
3. Người dùng không thể truy cập website an toàn
4. Cần issue certificate mới để khôi phục

**Lưu ý:**
- Browser cần có OCSP checking enabled để detect revoked certificate
- Một số browser cache OCSP response, có thể mất vài phút để cập nhật
- Chrome: `chrome://flags/#enable-ocsp-checking`
- Firefox: Settings → Privacy & Security → Enable OCSP

---

## Scenario 4: OCSP Real-time Revocation Checking

### Mục đích
Demo OCSP (Online Certificate Status Protocol) cho kiểm tra revocation real-time.

**OCSP là gì?**
- Online Certificate Status Protocol - giao thức kiểm tra trạng thái certificate real-time
- Client gửi request đến OCSP responder với serial number của certificate
- OCSP responder trả về: GOOD, REVOKED, hoặc UNKNOWN
- Ưu điểm: Kiểm tra nhanh, không cần download toàn bộ CRL

**So sánh OCSP vs CRL:**
```
OCSP:  Client → "Cert #1001 còn hợp lệ?" → OCSP Server → "GOOD" (real-time)
CRL:   Client → Download CRL (có thể lớn) → Tự kiểm tra trong list
```

### Các bước thực thi

#### Step 1: Setup OCSP responder
```bash
sudo scripts/setup-ocsp.sh
```

**Output mong đợi:**
```
[INFO] Setting up OCSP Responder...
[INFO] Generating OCSP signing key...
[INFO] Creating OCSP certificate...
Enter pass phrase for /root/ca/intermediate/private/intermediate.key.pem:
[INFO] OCSP certificate created
[INFO] Creating OCSP responder script...
[INFO] OCSP setup complete!

OCSP Responder Information:
  Certificate: /root/ca/intermediate/certs/ocsp.cert.pem
  Key: /root/ca/intermediate/private/ocsp.key.pem
  Port: 8888

To start OCSP responder:
  sudo /root/ca/intermediate/ocsp-responder.sh
```

#### Step 2: Start OCSP responder
```bash
sudo /root/ca/intermediate/ocsp-responder.sh &
```

**Output mong đợi:**
```
[INFO] Starting OCSP Responder on port 8888...
Waiting for OCSP client connections...
```

#### Step 3: Ensure test certificates exist
```bash
# Certificate example.pki đã được tạo ở Scenario 2
# Tạo thêm certificate để revoke
sudo scripts/issue-certificate.sh server example.pki-ocsp-revoked
```

#### Step 4: Check OCSP status - Both should be GOOD
```bash
sudo scripts/check-ocsp.sh -f /root/ca/intermediate/certs/example.pki.cert.pem
```

**Output mong đợi:**
```
OCSP Status Check
========================================
Certificate: /root/ca/intermediate/certs/example.pki.cert.pem
Subject: CN = example.pki
OCSP URL: http://127.0.0.1:8888

Response verify OK
example.pki.cert.pem: good
        This Update: Jan 10 xx:xx:xx 2026 GMT

[✓] Certificate Status: GOOD
```

```bash
sudo scripts/check-ocsp.sh -f /root/ca/intermediate/certs/example.pki-ocsp-revoked.cert.pem
```

**Output mong đợi:**
```
OCSP Status Check
========================================
Certificate: /root/ca/intermediate/certs/example.pki-ocsp-revoked.cert.pem
Subject: CN = example.pki-ocsp-revoked

Response verify OK
example.pki-ocsp-revoked.cert.pem: good

[✓] Certificate Status: GOOD
```

#### Step 5: Revoke one certificate
```bash
sudo scripts/revoke-certificate.sh \
    /root/ca/intermediate/certs/example.pki-ocsp-revoked.cert.pem keyCompromise
```

**Output mong đợi:** (tương tự Scenario 3 Step 4)

#### Step 6: Check OCSP status again
```bash
# Valid certificate - should be GOOD
sudo scripts/check-ocsp.sh -f /root/ca/intermediate/certs/example.pki.cert.pem
```

**Output mong đợi:**
```
[✓] Certificate Status: GOOD
```

```bash
# Revoked certificate - should be REVOKED
sudo scripts/check-ocsp.sh -f /root/ca/intermediate/certs/example.pki-ocsp-revoked.cert.pem
```

**Output mong đợi:**
```
OCSP Status Check
========================================
Certificate: /root/ca/intermediate/certs/example.pki-ocsp-revoked.cert.pem
Subject: CN = example.pki-ocsp-revoked

Response verify OK
example.pki-ocsp-revoked.cert.pem: revoked
        This Update: Jan 10 xx:xx:xx 2026 GMT
        Reason: keyCompromise
        Revocation Time: Jan 10 xx:xx:xx 2026 GMT

[✗] Certificate Status: REVOKED
    Reason: keyCompromise
```

**Giải thích OCSP response:**
- `Response verify OK` - Chữ ký của OCSP responder hợp lệ
- `good` - Certificate còn hợp lệ
- `revoked` - Certificate đã bị thu hồi
- `This Update` - Thời điểm OCSP response được tạo
- `Reason` - Lý do revoke (keyCompromise, superseded, etc.)
- `Revocation Time` - Thời điểm certificate bị revoke

#### Step 7: Compare OCSP vs CRL

| Feature | OCSP | CRL |
|---------|------|-----|
| Real-time | Yes | No (periodic updates) |
| Bandwidth | Low (single cert) | High (full list) |
| Privacy | Lower (CA knows which certs checked) | Higher |
| Availability | Requires online responder | Can be cached |

---

## Scenario 5: Multiple Certificate Types

### Mục đích
So sánh các loại certificate: Server vs Client.

**Tại sao cần phân biệt Server và Client certificate?**
- **Server Certificate**: Xác thực server với client (HTTPS - client tin tưởng server)
- **Client Certificate**: Xác thực client với server (mTLS - server tin tưởng client)
- Khác biệt ở Extended Key Usage (EKU):
  - Server: `serverAuth` - chỉ dùng để xác thực server
  - Client: `clientAuth` - chỉ dùng để xác thực client

### Các bước thực thi

#### Step 1: Issue SERVER certificate
```bash
sudo scripts/issue-certificate.sh server example.pki
```

**Server certificate extensions:**
```
X509v3 extensions:
    X509v3 Basic Constraints:
        CA:FALSE
    Netscape Cert Type:
        SSL Server
    X509v3 Key Usage: critical
        Digital Signature, Key Encipherment
    X509v3 Extended Key Usage:
        TLS Web Server Authentication
    X509v3 Subject Alternative Name:
        DNS:example.pki
```

#### Step 2: Issue CLIENT certificate
```bash
sudo scripts/issue-certificate.sh client client@example.pki
```

**Client certificate extensions:**
```
X509v3 extensions:
    X509v3 Basic Constraints:
        CA:FALSE
    Netscape Cert Type:
        SSL Client, S/MIME
    X509v3 Key Usage: critical
        Non Repudiation, Digital Signature, Key Encipherment
    X509v3 Extended Key Usage:
        TLS Web Client Authentication, E-mail Protection
```

#### Step 3: Compare certificate purposes

| Feature | Server Certificate | Client Certificate |
|---------|-------------------|-------------------|
| Extended Key Usage | serverAuth | clientAuth, emailProtection |
| Key Usage | digitalSignature, keyEncipherment | nonRepudiation, digitalSignature, keyEncipherment |
| Netscape Cert Type | server | client, email |
| Use Case | HTTPS websites | mTLS, VPN, S/MIME |
| Validity | 398 days | 365 days |

**Giải thích chi tiết:**

**Server Certificate:**
- `serverAuth` - Browser kiểm tra EKU này khi kết nối HTTPS
- `Digital Signature, Key Encipherment` - Dùng trong TLS handshake
- Nếu thiếu `serverAuth`, browser sẽ báo lỗi SSL

**Client Certificate:**
- `clientAuth` - Server kiểm tra EKU này trong mTLS
- `emailProtection` - Dùng cho S/MIME email signing/encryption
- `nonRepudiation` - Chứng minh client không thể từ chối đã ký

**Ứng dụng thực tế:**
```
HTTPS (một chiều):
  Client ──verify server cert──> Server

mTLS (hai chiều):
  Client <──verify certs──> Server
  (Cả hai bên xác thực lẫn nhau)
```

---

## Scenario 6: Certificate Expiration Monitoring

### Mục đích
Kiểm tra và giám sát thời hạn certificate.

**Tại sao giám sát expiration quan trọng?**
- Certificate hết hạn = website down (HTTPS không hoạt động)
- Browser hiển thị cảnh báo bảo mật nghiêm trọng
- Cần renew trước khi hết hạn để tránh downtime

### Các bước thực thi

#### Step 1: Check all certificates in CA
```bash
sudo scripts/check-cert-expiry.sh -a
```

**Output mong đợi:**
```
Certificate Expiration Report
========================================
Scanning: /root/ca

[OK] /root/ca/rootca/certs/ca.cert.pem
     Subject: CN = Example Root CA
     Expires: Jan 6 2046 (7300 days remaining)

[OK] /root/ca/intermediate/certs/intermediate.cert.pem
     Subject: CN = Example Intermediate CA
     Expires: Jan 8 2036 (3650 days remaining)

[OK] /root/ca/intermediate/certs/example.pki.cert.pem
     Subject: CN = example.pki
     Expires: Feb 12 2027 (398 days remaining)

========================================
Summary:
  Total certificates: 3
  OK: 3
  Warning: 0
  Critical: 0
  Expired: 0
```

**Giải thích trạng thái:**

| Status | Ý nghĩa | Hành động |
|--------|---------|-----------|
| `[OK]` | Còn hạn > 30 ngày | Không cần làm gì |
| `[WARNING]` | Còn 7-30 ngày | Lên kế hoạch renew |
| `[CRITICAL]` | Còn < 7 ngày | Renew ngay lập tức |
| `[EXPIRED]` | Đã hết hạn | Certificate không còn hợp lệ |

**Thời hạn mặc định:**
- Root CA: 20 năm (7300 ngày)
- Intermediate CA: 10 năm (3650 ngày)
- Server certificate: 398 ngày (CA/Browser Forum requirement)
- Client certificate: 365 ngày (1 năm)

#### Step 2: Check specific certificate
```bash
sudo scripts/check-cert-expiry.sh -f /root/ca/intermediate/certs/example.pki.cert.pem
```

#### Step 3: Custom warning thresholds
```bash
sudo scripts/check-cert-expiry.sh -f /root/ca/intermediate/certs/example.pki.cert.pem -w 60 -c 14
```

**Output với thresholds:**
```
Certificate Expiration Check
========================================
Warning threshold: 60 days
Critical threshold: 14 days

File: /root/ca/intermediate/certs/example.pki.cert.pem
Days until expiration: 398
Status: [OK] Certificate is valid (expires in 398 days)
```

#### Step 4: Automation examples

**Cron job (daily check):**
```bash
# /etc/cron.d/cert-expiry-check
0 0 * * * root /root/ca/scripts/check-cert-expiry.sh -a | mail -s 'Certificate Expiry Report' admin@example.com
```

**Nagios/Zabbix monitoring:**
```bash
/root/ca/scripts/check-cert-expiry.sh -f /path/to/cert.pem
# Exit codes: 0=OK, 1=Error, 2=Critical, 3=Warning
```

---

## Scenario 7: Security Audit

### Mục đích
Kiểm tra bảo mật của CA infrastructure.

**Tại sao security audit quan trọng?**
- CA là điểm tin cậy trung tâm (Trust Anchor)
- Nếu CA bị xâm nhập → toàn bộ certificate không còn đáng tin
- Cần kiểm tra định kỳ: permissions, key strength, certificate validity

### Các bước thực thi

#### Step 1: Check file permissions
```bash
ls -la /root/ca/rootca/private/ca.key.pem
ls -la /root/ca/intermediate/private/intermediate.key.pem
ls -ld /root/ca/rootca/private
ls -ld /root/ca/intermediate/private
```

**Output mong đợi:**
```
-r-------- 1 root root xxxx Jan 10 xx:xx /root/ca/rootca/private/ca.key.pem
-r-------- 1 root root xxxx Jan 10 xx:xx /root/ca/intermediate/private/intermediate.key.pem
drwx------ 2 root root 4096 Jan 10 xx:xx /root/ca/rootca/private
drwx------ 2 root root 4096 Jan 10 xx:xx /root/ca/intermediate/private
```

**Permissions cần kiểm tra:**
- Private keys: `400` (r--------)
- Private directories: `700` (drwx------)

**Giải thích permissions:**
```
-r--------  =  400  =  Chỉ owner đọc được
               │││
               ││└─ Others: không có quyền
               │└── Group: không có quyền
               └─── Owner: read only

drwx------  =  700  =  Chỉ owner có full access
               │││
               ││└─ Others: không có quyền
               │└── Group: không có quyền
               └─── Owner: read + write + execute
```

**Tại sao quan trọng?**
- Nếu private key bị đọc bởi user khác → key bị lộ
- Attacker có private key → có thể giả mạo certificate

#### Step 2: Verify certificate signatures
```bash
# Check Root CA is self-signed
SUBJECT=$(openssl x509 -in /root/ca/rootca/certs/ca.cert.pem -noout -subject | cut -d= -f2-)
ISSUER=$(openssl x509 -in /root/ca/rootca/certs/ca.cert.pem -noout -issuer | cut -d= -f2-)

if [ "$SUBJECT" = "$ISSUER" ]; then
    echo "Root CA is self-signed ✓"
fi

# Verify Intermediate CA signed by Root CA
openssl verify -CAfile /root/ca/rootca/certs/ca.cert.pem \
    /root/ca/intermediate/certs/intermediate.cert.pem
```

**Output mong đợi:**
```
Root CA is self-signed ✓
/root/ca/intermediate/certs/intermediate.cert.pem: OK
```

#### Step 3: Check key strength
```bash
openssl rsa -in /root/ca/rootca/private/ca.key.pem -noout -text 2>/dev/null | grep "Private-Key"
```

**Output mong đợi:**
```
Encrypted (good!)
# Hoặc nếu có passphrase đúng:
Private-Key: (4096 bit, 2 primes)
```

#### Step 4: Audit CA database
```bash
echo "Certificates issued by Intermediate CA:"
echo "Total: $(wc -l < /root/ca/intermediate/index.txt)"
echo "Valid: $(grep "^V" /root/ca/intermediate/index.txt | wc -l)"
echo "Revoked: $(grep "^R" /root/ca/intermediate/index.txt | wc -l)"
echo ""
echo "Recent entries:"
tail -5 /root/ca/intermediate/index.txt
```

**Output mong đợi:**
```
Certificates issued by Intermediate CA:
Total: 4
Valid: 2
Revoked: 2

Recent entries:
R	270212150601Z	260110150706Z,keyCompromise	1000	unknown	/C=VN/ST=Hanoi/L=Hanoi/CN=example.pki
V	270212151000Z		1001	unknown	/C=VN/ST=Hanoi/L=Hanoi/CN=example.pki-ocsp-revoked
R	270212151100Z	260110151200Z,keyCompromise	1001	unknown	/C=VN/ST=Hanoi/L=Hanoi/CN=example.pki-ocsp-revoked
V	270212152000Z		1002	unknown	/C=VN/ST=Hanoi/L=Hanoi/CN=client@example.pki
```

**Database format:**
```
Status | Expiry | Revocation | Serial | Unknown | Subject
V      = Valid
R      = Revoked
E      = Expired
```

**Giải thích từng cột trong index.txt:**
```
R   270212150601Z   260110150706Z,keyCompromise   1000  unknown  /C=VN/ST=Hanoi/L=Hanoi/CN=example.pki
│   │               │                             │     │        │
│   │               │                             │     │        └─ Subject (DN)
│   │               │                             │     └────────── Filename hoặc "unknown"
│   │               │                             └──────────────── Serial number (hex)
│   │               └──────────────────────────────────────────────  Revocation date + reason
│   └──────────────────────────────────────────────────────────────  Expiry date (YYMMDDHHMMSSZ)
└──────────────────────────────────────────────────────────────────  Status (V/R/E)

V   270212152000Z                                 1002  unknown  /CN=client@example.pki
                  │
                  └─ (trống) = không có revocation info khi V
```

#### Step 5: Security recommendations

| Best Practice | Status | Notes |
|--------------|--------|-------|
| Root CA offline | Recommended | Air-gapped after setup |
| Keys encrypted | Required | AES-256-CBC |
| HSM storage | Production | For high-security |
| Regular backups | Required | Encrypted, offsite |
| Audit logging | Recommended | Track all operations |
| Key rotation | Policy | Yearly or per policy |
| Multi-person approval | Production | For Root CA operations |
| Physical security | Required | Secure server room |

---

## Scenario 8: Cleanup Demo Certificates

### Mục đích
Xóa các certificate demo, giữ nguyên CA infrastructure.

### Các bước thực thi

```bash
sudo tests/test-scenarios.sh 8
```

**Output mong đợi:**
```
═══════════════════════════════════════════════════════════════════
  SCENARIO 8: Cleanup Demo Certificates
═══════════════════════════════════════════════════════════════════

▶ This will remove test certificates created during demos
WARNING: This will NOT remove the CA itself, only test certificates

Continue? (yes/no): yes
▶ Removing demo certificates...
Removing: /root/ca/intermediate/certs/example.pki.cert.pem
Removing: /root/ca/intermediate/private/example.pki.key.pem
Removing: /root/ca/intermediate/certs/example.pki-ocsp-revoked.cert.pem
Removing: /root/ca/intermediate/private/example.pki-ocsp-revoked.key.pem
Removing: /root/ca/intermediate/certs/client@example.pki.cert.pem
Removing: /root/ca/intermediate/private/client@example.pki.key.pem
▶ Regenerating CRL...
✓ Cleanup completed!
ℹ CA infrastructure is still intact and ready for use
```

**Certificates bị xóa:**
- `example.pki` (server, revoked trong Scenario 3)
- `example.pki-ocsp-revoked` (server, revoked trong Scenario 4)
- `client@example.pki` (client)

---

## Troubleshooting

### Lỗi: Certificate already exists in database

```
ERROR: There is already a certificate for /C=VN/ST=Hanoi/L=Hanoi/CN=example.pki
```

**Giải pháp:**
```bash
# Xóa entry trong database
sudo sed -i.bak '/CN=example\.pki/d' /root/ca/intermediate/index.txt
# Tạo lại certificate
sudo scripts/issue-certificate.sh server example.pki
```

### Lỗi: Cannot find CA chain file

```
[✗] Cannot find CA chain file
```

**Giải pháp:** Chạy với `sudo`:
```bash
sudo scripts/check-ocsp.sh -f /path/to/cert.pem
```

### Lỗi: Bad decrypt / Wrong passphrase

```
error in pkcs12
bad decrypt
```

**Giải pháp:** Sử dụng passphrase mặc định: `P@ssw0rd!@#123`

### Lỗi: OCSP responder not running

```
connect: Connection refused
```

**Giải pháp:**
```bash
# Khởi động OCSP responder
sudo /root/ca/intermediate/ocsp-responder.sh &
# Kiểm tra
netstat -tlnp | grep 8888
```

---

## Quick Reference

| Task | Command |
|------|---------|
| Setup CA | `sudo scripts/setup-ca.sh` |
| Issue server cert | `sudo scripts/issue-certificate.sh server example.pki` |
| Issue client cert | `sudo scripts/issue-certificate.sh client user@example.pki` |
| Revoke cert | `sudo scripts/revoke-certificate.sh /path/to/cert.pem keyCompromise` |
| Check OCSP | `sudo scripts/check-ocsp.sh -f /path/to/cert.pem` |
| Check expiry | `sudo scripts/check-cert-expiry.sh -a` |
| Verify chain | `openssl verify -CAfile ca-chain.cert.pem cert.pem` |
| View CRL | `openssl crl -in intermediate.crl.pem -noout -text` |
| Run all tests | `sudo tests/test-scenarios.sh 0` |

### Certificate Files

| File | Mục đích |
|------|----------|
| `example.pki.cert.pem` | Server certificate (chỉ cert) |
| `example.pki.bundle.pem` | **Server certificate + Intermediate (dùng cho web server)** |
| `example.pki.key.pem` | Private key |
| `ca-chain.cert.pem` | Chain file (Intermediate + Root CA) |

**QUAN TRỌNG:** Khi cấu hình web server (Nginx, Apache, Python), luôn sử dụng file `.bundle.pem`!

---

**Author:** CA Implementation Project
**Last Updated:** January 2026
