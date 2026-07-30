# DeviceBridge-dist

Signed release binaries for `devicebridge-agent`. The source code repo (`DeviceBridge`) is private;
this repo only receives audited, secret-free, cosign-signed build artifacts published by its CI.

## Install

```
curl -fsSL https://github.com/Digital-Dynamics-Corporation/DeviceBridge-dist/releases/latest/download/install.sh | sh
```

## Verify

Each release includes `SHA256SUMS`, `SHA256SUMS.sig`, and `SHA256SUMS.pem` (Sigstore keyless signature).

```
cosign verify-blob --certificate SHA256SUMS.pem --signature SHA256SUMS.sig SHA256SUMS
```
