#!/usr/bin/env bash
# Gera os valores base64 dos secrets usados pelo workflow build-ipa.yml.
#
# Uso:
#   ./scripts/encode_ios_signing_secrets.sh \
#     /caminho/Certificates.p12 \
#     /caminho/BIS_App_Store.mobileprovision
#
# Em seguida, cadastre no GitHub:
#   Settings → Secrets and variables → Actions
#   - IOS_CERTIFICATE_BASE64
#   - IOS_CERTIFICATE_PASSWORD
#   - IOS_PROVISION_PROFILE_BASE64
#   - IOS_KEYCHAIN_PASSWORD  (senha qualquer, só para o keychain temporário do runner)

set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Uso: $0 <certificate.p12> <profile.mobileprovision>"
  exit 1
fi

CERT_PATH="$1"
PROFILE_PATH="$2"

if [ ! -f "$CERT_PATH" ]; then
  echo "Certificado não encontrado: $CERT_PATH"
  exit 1
fi

if [ ! -f "$PROFILE_PATH" ]; then
  echo "Provisioning profile não encontrado: $PROFILE_PATH"
  exit 1
fi

echo "=== IOS_CERTIFICATE_BASE64 ==="
base64 -i "$CERT_PATH" | tr -d '\n'
echo
echo
echo "=== IOS_PROVISION_PROFILE_BASE64 ==="
base64 -i "$PROFILE_PATH" | tr -d '\n'
echo
echo
echo "Cadastre também:"
echo "  IOS_CERTIFICATE_PASSWORD = senha do .p12"
echo "  IOS_KEYCHAIN_PASSWORD    = senha qualquer para o keychain do CI"
