#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "usage: $0 <output-dir> <passphrase>" >&2
  exit 1
fi

out_dir="$1"
passphrase="$2"

mkdir -p "$out_dir"

ed_plain="$out_dir/ed25519-plain.pem"
ed_enc="$out_dir/ed25519-encrypted.pem"
ed_cert="$out_dir/ed25519-cert.pem"

p256_plain="$out_dir/p256-plain.pem"
p256_enc="$out_dir/p256-encrypted.pem"
p256_cert="$out_dir/p256-cert.pem"

openssl genpkey -algorithm ED25519 -out "$ed_plain"
openssl pkcs8 \
  -topk8 \
  -in "$ed_plain" \
  -out "$ed_enc" \
  -passout "pass:$passphrase" \
  -v2 aes-256-cbc \
  -iter 10000
openssl req \
  -new \
  -x509 \
  -key "$ed_plain" \
  -out "$ed_cert" \
  -subj "/CN=secfw-test-ed25519" \
  -days 365

openssl genpkey \
  -algorithm EC \
  -pkeyopt ec_paramgen_curve:P-256 \
  -out "$p256_plain"
openssl pkcs8 \
  -topk8 \
  -in "$p256_plain" \
  -out "$p256_enc" \
  -passout "pass:$passphrase" \
  -v2 aes-256-cbc \
  -iter 10000
openssl req \
  -new \
  -x509 \
  -key "$p256_plain" \
  -out "$p256_cert" \
  -subj "/CN=secfw-test-p256" \
  -days 365

rm -f "$ed_plain" "$p256_plain"
