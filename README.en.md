# secfw Usage Guide

English | [中文](./README.md)

> A Rust-based firmware packer for CLI, CI, and release pipelines

**Command:** `secfw`

## Overview

`secfw` currently does one thing: it packages firmware bytes into a unified format, with explicit switches for signing and encryption.

It is intended for build scripts, CI/CD, release pipelines, and cloud services. It does not handle device-side unpacking, verification, decryption, or certificate-chain validation.

## Quick Start

```bash
# Show the top-level help
secfw --help

# Show the pack subcommand help
secfw pack --help

# Sign only
export SECFW_SIGN_KEY_PASS='secret'
secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 7 \
  --sign \
  --sign-key signer-key.pem \
  --sig-algo ed25519

# Encrypt only
export SECFW_AES256_KEY_B64='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='
secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 7 \
  --encrypt \
  --key-id 7

# Sign + encrypt
export SECFW_SIGN_KEY_PASS='secret'
export SECFW_AES256_KEY_B64='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='
secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 42 \
  --metadata metadata.bin \
  --sign \
  --sign-key signer-key.pem \
  --cert-chain chain.pem \
  --sig-algo p256 \
  --encrypt \
  --key-id 7
```

## Test Material Generation

The repository provides an `openssl`-based script for generating real test materials:

```bash
bash scripts/generate-test-materials.sh <output-dir> <passphrase>
```

It generates:

- `ed25519-plain.pem`
- `ed25519-encrypted.pem`
- `ed25519-cert.pem`
- `p256-plain.pem`
- `p256-encrypted.pem`
- `p256-cert.pem`

Notes:

- `<output-dir>` is the output directory
- `<passphrase>` is the passphrase used for encrypted private keys
- The script keeps the encrypted PEM files and certificates, and removes the plain private keys

## Startup Options

- `--help` - Show help

Notes:

- `secfw` currently exposes one subcommand: `pack`
- `secfw --help` prints the repository URL at the end

## Command Overview

### Packaging

- `pack` - Package input firmware into the unified format

### Help

- `help [command]` - Show the top-level help or subcommand help

## Command Reference

### `pack`

```bash
secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 42 \
  --sign \
  --sign-key signer-key.pem \
  --sig-algo ed25519 \
  --encrypt \
  --key-id 9
```

Options:

- `--input <FILE>` - Input firmware file
- `--output <FILE>` - Output package file
- `--fw-version <U32>` - Firmware version number
- `--metadata <FILE>` - Optional metadata file
- `--sign` - Enable signing
- `--sign-key <FILE>` - Signing private-key PEM file
- `--cert-chain <FILE>` - Optional certificate-chain file
- `--sig-algo <ed25519|p256>` - Signing algorithm
- `--encrypt` - Enable encryption
- `--key-id <U32>` - Encryption key ID

Notes:

- At least one of `--sign` or `--encrypt` must be enabled
- When `--sign` is enabled, both `--sign-key` and `--sig-algo` are required
- When `--encrypt` is enabled, `--key-id` is required
- `--key-id` must not be `0` in encryption mode
- `--metadata` and `--cert-chain` are optional and default to empty when omitted

## Environment Variables

### Signing

- `SECFW_SIGN_KEY_PASS`
  - Required and non-empty when `--sign` is enabled
  - Used to decrypt the passphrase-protected PKCS#8 PEM private key

### Encryption

- `SECFW_AES256_KEY_B64`
  - Required when `--encrypt` is enabled
  - Must be a base64-encoded 32-byte AES-256 key

## Examples

### Sign only

```bash
export SECFW_SIGN_KEY_PASS='secret'

secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 7 \
  --sign \
  --sign-key signer-key.pem \
  --sig-algo ed25519
```

### Encrypt only

```bash
export SECFW_AES256_KEY_B64='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='

secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 7 \
  --encrypt \
  --key-id 7
```

### Sign + encrypt

```bash
export SECFW_SIGN_KEY_PASS='secret'
export SECFW_AES256_KEY_B64='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='

secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 42 \
  --metadata metadata.bin \
  --sign \
  --sign-key signer-key.pem \
  --cert-chain chain.pem \
  --sig-algo p256 \
  --encrypt \
  --key-id 9
```
