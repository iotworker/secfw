# secfw 使用说明

中文 | [English](./README.en.md)

> 一个用 Rust 实现的固件打包工具，面向 CLI / CI / 发布流水线

**命令：** `secfw`

## 概览

`secfw` 目前只做一件事：把固件字节打成统一包格式，并按显式开关决定是否签名、是否加密。

它适合放在构建脚本、CI/CD、发布流水线或云端服务里使用，不负责设备侧解包、验签、解密或证书链校验。

## 快速上手

```bash
# 查看总帮助
secfw --help

# 查看打包命令帮助
secfw pack --help

# 只签名
export SECFW_SIGN_KEY_PASS='secret'
secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 7 \
  --sign \
  --sign-key signer-key.pem \
  --sig-algo ed25519

# 只加密
export SECFW_AES256_KEY_B64='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='
secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 7 \
  --encrypt \
  --key-id 7

# 签名 + 加密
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

## 启动参数

- `--help` - 查看帮助

说明：

- `secfw` 现在只有一个子命令：`pack`
- 运行 `secfw --help` 会在末尾显示仓库地址

## 命令总览

### 打包

- `pack` - 将输入固件打包为统一格式

### 帮助

- `help [command]` - 查看总帮助或子命令帮助

## 命令参考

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

参数：

- `--input <FILE>` - 输入固件文件
- `--output <FILE>` - 输出包文件
- `--fw-version <U32>` - 固件版本号
- `--metadata <FILE>` - 可选 metadata 文件
- `--sign` - 启用签名
- `--sign-key <FILE>` - 签名私钥 PEM 文件
- `--cert-chain <FILE>` - 可选证书链文件
- `--sig-algo <ed25519|p256>` - 签名算法
- `--encrypt` - 启用加密
- `--key-id <U32>` - 加密密钥 ID

说明：

- 至少要启用一个：`--sign` 或 `--encrypt`
- 启用 `--sign` 时，必须同时提供 `--sign-key` 和 `--sig-algo`
- 启用 `--encrypt` 时，必须同时提供 `--key-id`
- `--key-id` 在加密模式下不能为 `0`
- `--metadata` 和 `--cert-chain` 都是可选项，不传时默认为空

## 环境变量

### 签名

- `SECFW_SIGN_KEY_PASS`
  - 启用 `--sign` 时必须存在且非空
  - 用于解密受口令保护的 PKCS#8 PEM 私钥

### 加密

- `SECFW_AES256_KEY_B64`
  - 启用 `--encrypt` 时必须存在
  - 必须是 base64 编码后的 32 字节 AES-256 key

## 使用示例

### 只签名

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

### 只加密

```bash
export SECFW_AES256_KEY_B64='AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA='

secfw pack \
  --input firmware.bin \
  --output firmware.pkg \
  --fw-version 7 \
  --encrypt \
  --key-id 7
```

### 签名 + 加密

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

## 测试材料生成

仓库里提供了一个基于 `openssl` 的真实测试材料生成脚本：

```bash
bash scripts/generate-test-materials.sh <output-dir> <passphrase>
```

它会生成：

- `ed25519-plain.pem`
- `ed25519-encrypted.pem`
- `ed25519-cert.pem`
- `p256-plain.pem`
- `p256-encrypted.pem`
- `p256-cert.pem`

说明：

- `<output-dir>` 是输出目录
- `<passphrase>` 是加密私钥使用的口令
- 脚本会保留加密后的 PEM 和证书，删除明文私钥
