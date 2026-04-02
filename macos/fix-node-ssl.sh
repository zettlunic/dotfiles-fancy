#!/bin/bash
# Fix SELF_SIGNED_CERT_IN_CHAIN for Claude Code (and other Node.js/Bun tools)
# behind a corporate TLS-intercepting proxy.
#
# What it does:
#   1. Exports all macOS system + corporate CA certs into a single PEM bundle
#   2. Sets NODE_EXTRA_CA_CERTS in ~/.zshenv so Node.js trusts them
#   3. Sets SSL_CERT_FILE so Bun's native TLS (BoringSSL) also trusts them
#
# Usage: bash fix-node-ssl.sh

set -euo pipefail

CERT_DIR="$HOME/.config/certs"
BUNDLE="$CERT_DIR/ca-bundle.pem"
ZSHENV="$HOME/.zshenv"

mkdir -p "$CERT_DIR"

echo "Exporting CA certificates..."
security find-certificate -a -p \
  /System/Library/Keychains/SystemRootCertificates.keychain \
  /Library/Keychains/System.keychain \
  > "$BUNDLE" 2>/dev/null

COUNT=$(grep -c 'BEGIN CERTIFICATE' "$BUNDLE")
echo "Exported $COUNT certificates to $BUNDLE"

if grep -q 'NODE_EXTRA_CA_CERTS' "$ZSHENV" 2>/dev/null; then
  echo "NODE_EXTRA_CA_CERTS already set in $ZSHENV — skipping."
else
  printf '\n# Corporate proxy CA bundle for Node.js (fixes SELF_SIGNED_CERT_IN_CHAIN)\nexport NODE_EXTRA_CA_CERTS="$HOME/.config/certs/ca-bundle.pem"\n' >> "$ZSHENV"
  echo "Added NODE_EXTRA_CA_CERTS to $ZSHENV"
fi

if grep -q 'SSL_CERT_FILE' "$ZSHENV" 2>/dev/null; then
  echo "SSL_CERT_FILE already set in $ZSHENV — skipping."
else
  printf '\n# Same bundle for Bun/BoringSSL native TLS (Claude Code uses Bun under the hood)\nexport SSL_CERT_FILE="$HOME/.config/certs/ca-bundle.pem"\n' >> "$ZSHENV"
  echo "Added SSL_CERT_FILE to $ZSHENV"
fi

echo ""
echo "Done! Open a new terminal and try Claude Code again."
