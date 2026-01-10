#!/bin/bash

################################################################################
# Script: setup-example-pki.sh
# Description: Setup HTTPS web server với domain example.pki sử dụng Python
# Usage: sudo ./setup-example-pki.sh
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

print_header() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

print_step() {
    echo -e "${GREEN}[+]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_info() {
    echo -e "${YELLOW}[ℹ]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    print_error "Please run as root (sudo ./setup-example-pki.sh)"
    exit 1
fi

CA_ROOT="/root/ca"
DOMAIN="example.pki"
SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../scripts" && pwd)"
WEB_DIR="/tmp/example-pki-web"
PORT=443

print_header "Setup HTTPS Web Server - $DOMAIN (Python)"

# Step 1: Check Python3
print_step "Step 1: Checking Python3..."
if ! command -v python3 > /dev/null 2>&1; then
    print_error "Python3 not found! Please install Python3"
    exit 1
fi
PYTHON_VERSION=$(python3 --version)
print_success "Python3 found: $PYTHON_VERSION"

# Step 2: Check CA exists
print_step "Step 2: Checking CA infrastructure..."
if [ ! -d "$CA_ROOT" ]; then
    print_error "CA not found! Please run setup-ca.sh first"
    print_info "Run: cd ../../scripts && sudo ./setup-ca.sh"
    exit 1
fi
print_success "CA infrastructure found"

# Step 3: Add domain to /etc/hosts
print_step "Step 3: Adding $DOMAIN to /etc/hosts..."
if grep -q "^127.0.0.1.*$DOMAIN" /etc/hosts; then
    print_info "$DOMAIN already in /etc/hosts"
else
    echo "127.0.0.1 $DOMAIN" | tee -a /etc/hosts > /dev/null
    print_success "Added $DOMAIN to /etc/hosts"
fi

# Verify DNS resolution
if ping -c 1 $DOMAIN > /dev/null 2>&1; then
    print_success "Domain $DOMAIN resolves to localhost"
else
    print_error "Failed to resolve $DOMAIN"
    exit 1
fi

# Step 4: Issue certificate
print_step "Step 4: Issuing certificate for $DOMAIN..."
CERT_FILE="$CA_ROOT/intermediate/certs/$DOMAIN.cert.pem"
KEY_FILE="$CA_ROOT/intermediate/private/$DOMAIN.key.pem"

if [ -f "$CERT_FILE" ]; then
    print_info "Certificate already exists for $DOMAIN"
    read -p "   Do you want to use existing certificate? (y/n): " USE_EXISTING
    if [ "$USE_EXISTING" != "y" ]; then
        print_info "Revoking old certificate and issuing new one..."
        cd "$SCRIPTS_DIR"
        ./revoke-certificate.sh "$CERT_FILE" superseded 2>/dev/null || true
        ./issue-certificate.sh server "$DOMAIN"
        print_success "New certificate issued for $DOMAIN"
    fi
else
    cd "$SCRIPTS_DIR"
    ./issue-certificate.sh server "$DOMAIN"
    print_success "Certificate issued for $DOMAIN"
fi

# Step 4b: Create certificate bundle (cert + intermediate chain)
print_step "Step 4b: Creating certificate bundle..."
BUNDLE_FILE="$CA_ROOT/intermediate/certs/$DOMAIN.bundle.pem"
INTERMEDIATE_CERT="$CA_ROOT/intermediate/certs/intermediate.cert.pem"

cat "$CERT_FILE" "$INTERMEDIATE_CERT" > "$BUNDLE_FILE"
chmod 444 "$BUNDLE_FILE"
print_success "Certificate bundle created: $BUNDLE_FILE"

# Step 5: Create web directory and content
print_step "Step 5: Creating web content..."
mkdir -p "$WEB_DIR"

cat > "$WEB_DIR/index.html" << 'EOFHTML'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Example PKI - HTTPS Demo</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 1000px;
            margin: 30px auto;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 15px;
            padding: 40px;
            box-shadow: 0 8px 32px 0 rgba(31, 38, 135, 0.37);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.18);
        }
        h1 {
            text-align: center;
            font-size: 3em;
            margin-bottom: 20px;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
            animation: fadeInDown 1s;
        }
        .lock-icon {
            font-size: 4em;
            text-align: center;
            margin: 20px 0;
            animation: bounce 2s infinite;
        }
        @keyframes bounce {
            0%, 20%, 50%, 80%, 100% { transform: translateY(0); }
            40% { transform: translateY(-20px); }
            60% { transform: translateY(-10px); }
        }
        @keyframes fadeInDown {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .status {
            text-align: center;
            font-size: 1.8em;
            color: #90EE90;
            margin: 30px 0;
            font-weight: bold;
            animation: pulse 2s infinite;
        }
        @keyframes pulse {
            0% { opacity: 1; }
            50% { opacity: 0.7; }
            100% { opacity: 1; }
        }
        .info-box {
            background: rgba(255, 255, 255, 0.15);
            padding: 25px;
            border-radius: 10px;
            margin: 25px 0;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            transition: transform 0.3s, box-shadow 0.3s;
        }
        .info-box:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 12px rgba(0,0,0,0.2);
        }
        .info-box h2 {
            margin-bottom: 15px;
            border-bottom: 2px solid rgba(255,255,255,0.3);
            padding-bottom: 10px;
            font-size: 1.5em;
        }
        ul { line-height: 2; padding-left: 25px; }
        li { margin: 10px 0; }
        .badge {
            display: inline-block;
            padding: 5px 12px;
            background: #4CAF50;
            border-radius: 5px;
            font-weight: bold;
            font-size: 0.9em;
            margin-left: 10px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.2);
        }
        .badge.warning { background: #FF9800; }
        code {
            background: rgba(0, 0, 0, 0.4);
            padding: 3px 8px;
            border-radius: 4px;
            font-family: 'Courier New', monospace;
            font-size: 0.95em;
        }
        pre {
            background: rgba(0,0,0,0.4);
            padding: 20px;
            border-radius: 8px;
            overflow-x: auto;
            font-size: 0.9em;
            border-left: 4px solid #4CAF50;
            margin: 15px 0;
        }
        .grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        .card {
            background: rgba(255, 255, 255, 0.1);
            padding: 20px;
            border-radius: 10px;
            text-align: center;
            transition: all 0.3s;
        }
        .card:hover {
            background: rgba(255, 255, 255, 0.2);
            transform: scale(1.05);
        }
        .card-icon { font-size: 3em; margin-bottom: 10px; }
        .footer {
            text-align: center;
            margin-top: 40px;
            padding-top: 20px;
            border-top: 1px solid rgba(255,255,255,0.3);
            font-size: 0.9em;
            opacity: 0.9;
        }
        .highlight {
            background: rgba(255, 255, 0, 0.2);
            padding: 2px 5px;
            border-radius: 3px;
        }
        a {
            color: #90EE90;
            text-decoration: none;
            font-weight: bold;
            transition: color 0.3s;
        }
        a:hover {
            color: #ffffff;
            text-decoration: underline;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="lock-icon">🔒</div>
        <h1>Example PKI</h1>
        <div class="status">✓ HTTPS Connection Successful!</div>

        <div class="info-box">
            <h2>📋 Certificate Details</h2>
            <ul>
                <li><strong>Domain:</strong> <span class="highlight">example.pki</span></li>
                <li><strong>Issued by:</strong> Intermediate CA <span class="badge">Trusted</span></li>
                <li><strong>Root CA:</strong> Custom PKI Root CA</li>
                <li><strong>Web Server:</strong> Python HTTPS Server <span class="badge">Simple</span></li>
                <li><strong>Port:</strong> 443 (HTTPS)</li>
            </ul>
        </div>

        <div class="grid">
            <div class="card">
                <div class="card-icon">🔐</div>
                <h3>Two-Tier CA</h3>
                <p>Root + Intermediate hierarchy</p>
            </div>
            <div class="card">
                <div class="card-icon">⚡</div>
                <h3>OCSP Support</h3>
                <p>Real-time revocation checking</p>
            </div>
            <div class="card">
                <div class="card-icon">🛡️</div>
                <h3>Modern TLS</h3>
                <p>TLS 1.2/1.3 encryption</p>
            </div>
            <div class="card">
                <div class="card-icon">🤖</div>
                <h3>Automated</h3>
                <p>Scripted management</p>
            </div>
        </div>

        <div class="info-box">
            <h2>🎯 PKI Features</h2>
            <ul>
                <li>✅ Custom Certificate Authority infrastructure</li>
                <li>✅ Automated certificate management</li>
                <li>✅ Certificate chain verification</li>
                <li>✅ HTTPS/TLS encryption</li>
                <li>✅ Python-based server (no Nginx!)</li>
            </ul>
        </div>

        <div class="info-box">
            <h2>🛠️ Verify Certificate</h2>
            <p>Click the <strong>🔒 padlock</strong> in address bar → View certificate details</p>
            <p>Or press <strong>F12</strong> → Security tab</p>
        </div>

        <div class="info-box">
            <h2>🎬 Demo: Certificate Revocation</h2>
            <pre>
# Revoke certificate
sudo ./scripts/revoke-certificate.sh \\
    /root/ca/intermediate/certs/example.pki.cert.pem

# Restart server → Browser shows error!

# Issue new certificate
sudo ./scripts/issue-certificate.sh server example.pki

# Restart server → Green padlock returns!
            </pre>
        </div>

        <div class="footer">
            <p><strong>CA Implementation - PKI Demo</strong></p>
            <p>Author: W0rkkd4tt | datnguyenlequoc@2001.com</p>
            <p>🔐 Powered by OpenSSL & Python</p>
        </div>
    </div>
</body>
</html>
EOFHTML

print_success "Web content created at $WEB_DIR"

# Step 6: Create Python HTTPS server script
print_step "Step 6: Creating Python HTTPS server script..."

cat > "$WEB_DIR/start_server.py" << 'EOFPYTHON'
#!/usr/bin/env python3
"""Simple HTTPS server using Python's built-in http.server"""

import http.server
import ssl
import sys
import os

HOST = '0.0.0.0'
PORT = 443
# Use bundle file (cert + intermediate chain) for full chain verification
CERT_FILE = '/root/ca/intermediate/certs/example.pki.bundle.pem'
KEY_FILE = '/root/ca/intermediate/private/example.pki.key.pem'

def main():
    if not os.path.exists(CERT_FILE):
        print(f"Error: Certificate not found: {CERT_FILE}")
        sys.exit(1)

    if not os.path.exists(KEY_FILE):
        print(f"Error: Private key not found: {KEY_FILE}")
        sys.exit(1)

    os.chdir(os.path.dirname(os.path.abspath(__file__)))

    server_address = (HOST, PORT)
    httpd = http.server.HTTPServer(server_address, http.server.SimpleHTTPRequestHandler)

    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.load_cert_chain(CERT_FILE, KEY_FILE)
    context.minimum_version = ssl.TLSVersion.TLSv1_2

    httpd.socket = context.wrap_socket(httpd.socket, server_side=True)

    print("=" * 70)
    print("  HTTPS Server Started!")
    print("=" * 70)
    print(f"  URL:  https://example.pki:{PORT}")
    print(f"  Cert: {CERT_FILE}")
    print(f"  Key:  {KEY_FILE}")
    print("=" * 70)
    print("\nPress Ctrl+C to stop\n")

    try:
        httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n\nServer stopped.")
        sys.exit(0)

if __name__ == '__main__':
    main()
EOFPYTHON

chmod +x "$WEB_DIR/start_server.py"
print_success "Python server script created"

# Step 7: Create systemd service
print_step "Step 7: Creating systemd service..."

cat > /etc/systemd/system/example-pki-server.service << EOFSERVICE
[Unit]
Description=Example PKI HTTPS Server (Python)
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=$WEB_DIR
ExecStart=/usr/bin/python3 $WEB_DIR/start_server.py
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOFSERVICE

systemctl daemon-reload
print_success "Systemd service created"

# Step 8: Check port 443
print_step "Step 8: Checking port 443..."
if netstat -tlnp 2>/dev/null | grep -q ":443 " || ss -tlnp 2>/dev/null | grep -q ":443 "; then
    print_info "Port 443 in use. Stopping other services..."
    systemctl stop nginx 2>/dev/null || service nginx stop 2>/dev/null || true
    fuser -k 443/tcp 2>/dev/null || true
    sleep 2
fi
print_success "Port 443 available"

print_header "Setup Complete!"

echo ""
echo -e "${GREEN}✓ HTTPS web server ready!${NC}"
echo ""
echo -e "${CYAN}══════════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}Next Steps:${NC}"
echo -e "${CYAN}══════════════════════════════════════════════════════════${NC}"
echo ""
echo "1. Import Root CA to browser:"
echo -e "   ${BLUE}sudo cp $CA_ROOT/rootca/certs/ca.cert.pem ~/Desktop/root-ca.crt${NC}"
echo "   Then: Settings → Certificates → Import root-ca.crt"
echo ""
echo "2. Start server:"
echo -e "   ${BLUE}sudo python3 $WEB_DIR/start_server.py${NC}"
echo "   Or:"
echo -e "   ${BLUE}sudo systemctl start example-pki-server${NC}"
echo ""
echo "3. Open browser:"
echo -e "   ${GREEN}https://example.pki${NC}"
echo ""
echo "4. Test:"
echo -e "   ${BLUE}curl -v https://example.pki${NC}"
echo ""
echo -e "${CYAN}══════════════════════════════════════════════════════════${NC}"
echo ""
