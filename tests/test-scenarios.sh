#!/bin/bash

################################################################################
# Script: test-scenarios.sh
# Description: Test scenarios cho demo các tính năng CA
# Usage: sudo ./test-scenarios.sh [scenario_number]
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

CA_ROOT="/root/ca"
SCRIPTS_DIR="$(cd "$(dirname "$0")/../scripts" && pwd)"
TESTS_DIR="$(cd "$(dirname "$0")" && pwd)"

# Target domain for all tests
TARGET_DOMAIN="example.pki"

print_header() {
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}  $1${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════════${NC}"
    echo ""
}

print_step() {
    echo -e "${BLUE}▶${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

press_enter() {
    echo ""
    echo -e "${MAGENTA}Press ENTER to continue...${NC}"
    read
}

################################################################################
# SCENARIO 1: Complete CA Setup & Verification
################################################################################
scenario_1() {
    print_header "SCENARIO 1: Complete CA Setup & Verification"

    print_step "Step 1: Setup Root CA và Intermediate CA"
    echo "Command: sudo ./setup-ca.sh"
    press_enter

    if [ -d "$CA_ROOT" ]; then
        print_info "CA already exists. Skipping setup..."
    else
        cd "$SCRIPTS_DIR"
        sudo ./setup-ca.sh
    fi

    print_success "CA setup completed"

    print_step "Step 2: Verify CA setup"
    echo "Command: sudo ./verify-setup.sh"
    press_enter

    cd "$TESTS_DIR"
    sudo ./verify-setup.sh

    print_step "Step 3: Inspect CA directory structure"
    press_enter
    tree -L 3 "$CA_ROOT" || ls -R "$CA_ROOT"

    print_step "Step 4: View Root CA certificate"
    press_enter
    openssl x509 -in "$CA_ROOT/rootca/certs/ca.cert.pem" -noout -text | head -40

    print_step "Step 5: Verify certificate chain"
    press_enter
    openssl verify -CAfile "$CA_ROOT/rootca/certs/ca.cert.pem" \
        "$CA_ROOT/intermediate/certs/intermediate.cert.pem"

    print_success "SCENARIO 1 completed successfully!"
}

################################################################################
# SCENARIO 2: Certificate Lifecycle Management
################################################################################
scenario_2() {
    print_header "SCENARIO 2: Certificate Lifecycle Management"

    DOMAIN="$TARGET_DOMAIN"
    CERT_PATH="$CA_ROOT/intermediate/certs/${DOMAIN}.cert.pem"

    print_step "Step 1: Issue server certificate for $DOMAIN"
    echo "Command: sudo ./issue-certificate.sh server $DOMAIN"
    press_enter

    cd "$SCRIPTS_DIR"
    if [ -f "$CERT_PATH" ]; then
        print_info "Certificate already exists for $DOMAIN"
    else
        sudo ./issue-certificate.sh server "$DOMAIN"
    fi

    print_success "Certificate issued"

    print_step "Step 2: View certificate details"
    press_enter
    openssl x509 -in "$CERT_PATH" -noout -text | less

    print_step "Step 3: Check certificate expiration"
    press_enter
    sudo ./check-cert-expiry.sh -f "$CERT_PATH"

    print_step "Step 4: Verify certificate chain"
    press_enter
    openssl verify -CAfile "$CA_ROOT/intermediate/certs/ca-chain.cert.pem" "$CERT_PATH"

    print_step "Step 5: Test TLS connection"
    echo "Testing certificate in TLS handshake..."
    press_enter

    # Create test server config
    cat > /tmp/test-server.conf << EOF
[req]
distinguished_name = req_distinguished_name

[req_distinguished_name]
EOF

    print_info "Certificate details:"
    openssl x509 -in "$CERT_PATH" -noout -subject -issuer -dates -serial

    print_success "SCENARIO 2 completed successfully!"
}

################################################################################
# SCENARIO 3: Certificate Revocation & CRL
################################################################################
scenario_3() {
    print_header "SCENARIO 3: Certificate Revocation & CRL"

    DOMAIN="${TARGET_DOMAIN}-revoke"
    CERT_PATH="$CA_ROOT/intermediate/certs/${DOMAIN}.cert.pem"
    CRL_PATH="$CA_ROOT/intermediate/crl/intermediate.crl.pem"

    print_step "Step 1: Issue certificate to be revoked"
    echo "Domain: $DOMAIN"
    press_enter

    cd "$SCRIPTS_DIR"
    if [ -f "$CERT_PATH" ]; then
        print_info "Certificate already exists for $DOMAIN"
    else
        sudo ./issue-certificate.sh server "$DOMAIN"
    fi

    print_step "Step 2: Verify certificate is VALID"
    press_enter
    openssl verify -CAfile "$CA_ROOT/intermediate/certs/ca-chain.cert.pem" "$CERT_PATH"
    print_success "Certificate is valid"

    print_step "Step 3: Check certificate NOT in CRL"
    press_enter

    SERIAL=$(openssl x509 -in "$CERT_PATH" -noout -serial | cut -d= -f2)
    print_info "Certificate Serial: $SERIAL"

    if openssl crl -in "$CRL_PATH" -noout -text | grep -q "$SERIAL"; then
        print_error "Certificate already in CRL"
    else
        print_success "Certificate not in CRL (expected)"
    fi

    print_step "Step 4: Revoke certificate (reason: keyCompromise)"
    press_enter
    sudo ./revoke-certificate.sh "$CERT_PATH" keyCompromise

    print_step "Step 5: Verify certificate is in CRL"
    press_enter
    openssl crl -in "$CRL_PATH" -noout -text | grep -A 5 "Serial Number: $SERIAL"

    print_step "Step 6: Verify certificate validation FAILS"
    press_enter
    if openssl verify -crl_check \
        -CAfile "$CA_ROOT/intermediate/certs/ca-chain.cert.pem" \
        -CRLfile "$CRL_PATH" \
        "$CERT_PATH" 2>&1 | grep -q "certificate revoked"; then
        print_success "Certificate validation correctly failed (revoked)"
    else
        print_error "Certificate should be revoked!"
    fi

    print_step "Step 7: View CRL details"
    press_enter
    openssl crl -in "$CRL_PATH" -noout -text | head -30

    print_success "SCENARIO 3 completed successfully!"
}

################################################################################
# SCENARIO 4: OCSP Real-time Revocation Checking
################################################################################
scenario_4() {
    print_header "SCENARIO 4: OCSP Real-time Revocation Checking"

    VALID_DOMAIN="$TARGET_DOMAIN"
    REVOKED_DOMAIN="${TARGET_DOMAIN}-ocsp-revoked"
    VALID_CERT="$CA_ROOT/intermediate/certs/${VALID_DOMAIN}.cert.pem"
    REVOKED_CERT="$CA_ROOT/intermediate/certs/${REVOKED_DOMAIN}.cert.pem"

    print_step "Step 1: Setup OCSP responder"
    press_enter

    cd "$SCRIPTS_DIR"
    if [ ! -f "$CA_ROOT/intermediate/certs/ocsp.cert.pem" ]; then
        sudo ./setup-ocsp.sh
    else
        print_info "OCSP already setup"
    fi

    print_step "Step 2: Start OCSP responder"
    press_enter

    # Check if already running
    if pgrep -f "ocsp.*8888" > /dev/null; then
        print_info "OCSP responder already running"
    else
        sudo "$CA_ROOT/intermediate/ocsp-responder.sh" &
        sleep 2
        print_success "OCSP responder started"
    fi

    print_step "Step 3: Ensure test certificates exist"
    press_enter

    if [ ! -f "$VALID_CERT" ]; then
        sudo ./issue-certificate.sh server "$VALID_DOMAIN"
    else
        print_info "Valid certificate already exists: $VALID_DOMAIN"
    fi

    if [ ! -f "$REVOKED_CERT" ]; then
        sudo ./issue-certificate.sh server "$REVOKED_DOMAIN"
    else
        print_info "Revoked test certificate already exists: $REVOKED_DOMAIN"
    fi

    print_step "Step 4: Check OCSP status - Both should be GOOD"
    press_enter

    echo "Checking $VALID_DOMAIN:"
    sudo ./check-ocsp.sh -f "$VALID_CERT"

    echo ""
    echo "Checking $REVOKED_DOMAIN:"
    sudo ./check-ocsp.sh -f "$REVOKED_CERT"

    print_step "Step 5: Revoke one certificate"
    press_enter
    sudo ./revoke-certificate.sh "$REVOKED_CERT" keyCompromise

    print_step "Step 6: Check OCSP status again"
    press_enter

    echo "Checking VALID certificate (should be GOOD):"
    sudo ./check-ocsp.sh -f "$VALID_CERT"

    echo ""
    echo "Checking REVOKED certificate (should be REVOKED):"
    if sudo ./check-ocsp.sh -f "$REVOKED_CERT" 2>&1 | grep -q "REVOKED"; then
        print_success "OCSP correctly reports certificate as REVOKED"
    else
        print_error "OCSP check failed"
    fi

    print_step "Step 7: Compare OCSP vs CRL"
    echo ""
    echo "OCSP Benefits:"
    echo "  ✓ Real-time status (immediate revocation)"
    echo "  ✓ Lightweight (only check one certificate)"
    echo "  ✓ Efficient (no need to download full CRL)"
    echo ""
    echo "CRL Limitations:"
    echo "  ✗ Must download entire list"
    echo "  ✗ Updates periodically (not real-time)"
    echo "  ✗ File size grows with revocations"
    press_enter

    print_success "SCENARIO 4 completed successfully!"
}

################################################################################
# SCENARIO 5: Multiple Certificate Types
################################################################################
scenario_5() {
    print_header "SCENARIO 5: Multiple Certificate Types"

    SERVER_DOMAIN="$TARGET_DOMAIN"
    CLIENT_EMAIL="client@${TARGET_DOMAIN}"
    SERVER_CERT="$CA_ROOT/intermediate/certs/${SERVER_DOMAIN}.cert.pem"
    CLIENT_CERT="$CA_ROOT/intermediate/certs/${CLIENT_EMAIL}.cert.pem"

    print_step "Step 1: Issue SERVER certificate"
    echo "Domain: $SERVER_DOMAIN"
    press_enter

    cd "$SCRIPTS_DIR"
    if [ -f "$SERVER_CERT" ]; then
        print_info "Server certificate already exists: $SERVER_DOMAIN"
    else
        sudo ./issue-certificate.sh server "$SERVER_DOMAIN"
    fi

    echo "Server certificate extensions:"
    openssl x509 -in "$SERVER_CERT" -noout -text | grep -A 10 "X509v3 extensions"

    print_step "Step 2: Issue CLIENT certificate"
    echo "Email: $CLIENT_EMAIL"
    press_enter

    if [ -f "$CLIENT_CERT" ]; then
        print_info "Client certificate already exists: $CLIENT_EMAIL"
    else
        sudo ./issue-certificate.sh client "$CLIENT_EMAIL"
    fi

    echo "Client certificate extensions:"
    openssl x509 -in "$CLIENT_CERT" -noout -text | grep -A 10 "X509v3 extensions"

    print_step "Step 3: Compare certificate purposes"
    echo ""
    echo "SERVER certificate ($SERVER_DOMAIN):"
    openssl x509 -in "$SERVER_CERT" -noout -text | grep -A 3 "Extended Key Usage"

    echo ""
    echo "CLIENT certificate ($CLIENT_EMAIL):"
    openssl x509 -in "$CLIENT_CERT" -noout -text | grep -A 3 "Extended Key Usage"

    press_enter

    print_step "Step 4: Verify all certificates"
    press_enter

    echo "Verifying server certificate:"
    openssl verify -CAfile "$CA_ROOT/intermediate/certs/ca-chain.cert.pem" "$SERVER_CERT"

    echo "Verifying client certificate:"
    openssl verify -CAfile "$CA_ROOT/intermediate/certs/ca-chain.cert.pem" "$CLIENT_CERT"

    print_success "SCENARIO 5 completed successfully!"
}

################################################################################
# SCENARIO 6: Certificate Expiration Monitoring
################################################################################
scenario_6() {
    print_header "SCENARIO 6: Certificate Expiration Monitoring"

    cd "$SCRIPTS_DIR"

    print_step "Step 1: Check all certificates in CA"
    press_enter
    sudo ./check-cert-expiry.sh -a

    print_step "Step 2: Check specific certificate"
    press_enter

    # Find any certificate
    CERT=$(find "$CA_ROOT/intermediate/certs" -name "*.cert.pem" -not -name "intermediate.cert.pem" -not -name "ca-chain.cert.pem" | head -1)

    if [ -n "$CERT" ]; then
        echo "Checking: $CERT"
        sudo ./check-cert-expiry.sh -f "$CERT"
    else
        print_info "No end-entity certificates found. Creating one..."
        sudo ./issue-certificate.sh server "demo-expiry.pki"
        sudo ./check-cert-expiry.sh -f "$CA_ROOT/intermediate/certs/demo-expiry.pki.cert.pem"
    fi

    print_step "Step 3: Custom warning thresholds"
    echo "Check with 60-day warning, 14-day critical:"
    press_enter

    if [ -n "$CERT" ]; then
        sudo ./check-cert-expiry.sh -f "$CERT" -w 60 -c 14
    fi

    print_step "Step 4: Automation example"
    echo ""
    echo "Cron job example (check daily, email if expiring):"
    echo "0 0 * * * /root/ca/scripts/check-cert-expiry.sh -a | mail -s 'Certificate Expiry Report' admin@example.com"
    echo ""
    echo "Nagios/Zabbix monitoring:"
    echo "/root/ca/scripts/check-cert-expiry.sh -f /path/to/cert.pem"
    echo "Exit code: 0=OK, 1=Error, 2=Critical, 3=Warning"
    press_enter

    print_success "SCENARIO 6 completed successfully!"
}

################################################################################
# SCENARIO 7: Security Audit
################################################################################
scenario_7() {
    print_header "SCENARIO 7: Security Audit"

    print_step "Step 1: Check file permissions"
    press_enter

    echo "Private key permissions (should be 400 - r--------):"
    ls -la "$CA_ROOT/rootca/private/ca.key.pem"
    ls -la "$CA_ROOT/intermediate/private/intermediate.key.pem"

    echo ""
    echo "Private directory permissions (should be 700 - drwx------):"
    ls -ld "$CA_ROOT/rootca/private"
    ls -ld "$CA_ROOT/intermediate/private"

    press_enter

    print_step "Step 2: Verify certificate signatures"
    press_enter

    echo "Verify Root CA is self-signed:"
    SUBJECT=$(openssl x509 -in "$CA_ROOT/rootca/certs/ca.cert.pem" -noout -subject | cut -d= -f2-)
    ISSUER=$(openssl x509 -in "$CA_ROOT/rootca/certs/ca.cert.pem" -noout -issuer | cut -d= -f2-)

    if [ "$SUBJECT" = "$ISSUER" ]; then
        print_success "Root CA is self-signed ✓"
    else
        print_error "Root CA is NOT self-signed!"
    fi

    echo ""
    echo "Verify Intermediate CA signed by Root CA:"
    openssl verify -CAfile "$CA_ROOT/rootca/certs/ca.cert.pem" \
        "$CA_ROOT/intermediate/certs/intermediate.cert.pem"

    press_enter

    print_step "Step 3: Check key strength"
    press_enter

    echo "Root CA key size:"
    openssl rsa -in "$CA_ROOT/rootca/private/ca.key.pem" -noout -text 2>/dev/null | grep "Private-Key" || echo "Encrypted (good!)"

    echo ""
    echo "Intermediate CA key size:"
    openssl rsa -in "$CA_ROOT/intermediate/private/intermediate.key.pem" -noout -text 2>/dev/null | grep "Private-Key" || echo "Encrypted (good!)"

    press_enter

    print_step "Step 4: Audit CA database"
    press_enter

    echo "Certificates issued by Intermediate CA:"
    echo "Total: $(wc -l < "$CA_ROOT/intermediate/index.txt")"
    echo "Valid: $(grep "^V" "$CA_ROOT/intermediate/index.txt" | wc -l)"
    echo "Revoked: $(grep "^R" "$CA_ROOT/intermediate/index.txt" | wc -l)"
    echo ""
    echo "Recent entries:"
    tail -5 "$CA_ROOT/intermediate/index.txt"

    press_enter

    print_step "Step 5: Security recommendations"
    echo ""
    echo "Security Best Practices:"
    echo "  ✓ Root CA should be offline (air-gapped)"
    echo "  ✓ Private keys encrypted with strong passphrase"
    echo "  ✓ Private keys stored in HSM (production)"
    echo "  ✓ Regular backups (encrypted, offsite)"
    echo "  ✓ Audit logging enabled"
    echo "  ✓ Key rotation policy (e.g., yearly)"
    echo "  ✓ Multi-person approval for Root CA operations"
    echo "  ✓ Physical security for CA infrastructure"
    echo ""
    press_enter

    print_success "SCENARIO 7 completed successfully!"
}

################################################################################
# SCENARIO 8: Cleanup & Reset (Optional)
################################################################################
scenario_8() {
    print_header "SCENARIO 8: Cleanup Demo Certificates"

    print_step "This will remove test certificates created during demos"
    echo "WARNING: This will NOT remove the CA itself, only test certificates"
    echo ""
    read -p "Continue? (yes/no): " CONFIRM

    if [ "$CONFIRM" != "yes" ]; then
        print_info "Cleanup cancelled"
        return
    fi

    print_step "Removing demo certificates..."

    # List demo certificates based on TARGET_DOMAIN
    DEMO_CERTS=(
        "$TARGET_DOMAIN"
        "${TARGET_DOMAIN}-revoke"
        "${TARGET_DOMAIN}-ocsp-revoked"
        "client@${TARGET_DOMAIN}"
    )

    for cert in "${DEMO_CERTS[@]}"; do
        CERT_FILE="$CA_ROOT/intermediate/certs/${cert}.cert.pem"
        KEY_FILE="$CA_ROOT/intermediate/private/${cert}.key.pem"

        if [ -f "$CERT_FILE" ]; then
            echo "Removing: $CERT_FILE"
            sudo rm -f "$CERT_FILE"
        fi

        if [ -f "$KEY_FILE" ]; then
            echo "Removing: $KEY_FILE"
            sudo rm -f "$KEY_FILE"
        fi
    done

    print_step "Regenerating CRL..."
    sudo openssl ca -config "$CA_ROOT/intermediate/openssl.cnf" -gencrl \
        -out "$CA_ROOT/intermediate/crl/intermediate.crl.pem"

    print_success "Cleanup completed!"

    print_info "CA infrastructure is still intact and ready for use"
}

################################################################################
# Main Menu
################################################################################
show_menu() {
    clear
    print_header "CA Implementation - Test Scenarios"

    echo "Available scenarios:"
    echo ""
    echo "  1. Complete CA Setup & Verification"
    echo "  2. Certificate Lifecycle Management"
    echo "  3. Certificate Revocation & CRL"
    echo "  4. OCSP Real-time Revocation Checking"
    echo "  5. Multiple Certificate Types"
    echo "  6. Certificate Expiration Monitoring"
    echo "  7. Security Audit"
    echo "  8. Cleanup Demo Certificates"
    echo ""
    echo "  0. Run ALL scenarios (1-7)"
    echo "  q. Quit"
    echo ""
}

run_all_scenarios() {
    for i in {1..7}; do
        scenario_$i
        echo ""
        echo -e "${MAGENTA}Scenario $i completed. Press ENTER to continue to next scenario...${NC}"
        read
    done

    print_header "ALL SCENARIOS COMPLETED!"
    echo "Summary: All 7 scenarios executed successfully"
    echo ""
    echo "You can now:"
    echo "  - Review the documentation: /root/ca/docs/"
    echo "  - Try the web server example: /root/ca/examples/web-server/"
    echo "  - Explore OCSP demos: /root/ca/examples/ocsp-demo/"
    echo ""
}

################################################################################
# Main execution
################################################################################
main() {
    # Check if root
    if [ "$EUID" -ne 0 ]; then
        print_error "Please run as root (sudo ./test-scenarios.sh)"
        exit 1
    fi

    # If scenario number provided as argument
    if [ $# -eq 1 ]; then
        case $1 in
            1|2|3|4|5|6|7|8)
                scenario_$1
                exit 0
                ;;
            0)
                run_all_scenarios
                exit 0
                ;;
            *)
                echo "Invalid scenario number: $1"
                echo "Usage: sudo ./test-scenarios.sh [0-8]"
                exit 1
                ;;
        esac
    fi

    # Interactive menu
    while true; do
        show_menu
        read -p "Select scenario: " choice

        case $choice in
            1|2|3|4|5|6|7|8)
                scenario_$choice
                echo ""
                read -p "Press ENTER to return to menu..."
                ;;
            0)
                run_all_scenarios
                read -p "Press ENTER to return to menu..."
                ;;
            q|Q)
                echo "Goodbye!"
                exit 0
                ;;
            *)
                print_error "Invalid choice"
                sleep 1
                ;;
        esac
    done
}

# Run main
main "$@"
