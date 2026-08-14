# jwd
Simple CLI tool to decode JWTs.

## Usage
```
# Decode
jwd eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMiwicm9sZXMiOlsicmVhZCIsIndyaXRlIl19.5V5S32RkVmlVxloEMkQI1TwtGuMIKLOPNgrkQdLEaxU

# Decode and verify signature (Not implemented yet)
jwd --secret a-string-secret-at-least-256-bits-long eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMiwicm9sZXMiOlsicmVhZCIsIndyaXRlIl19.5V5S32RkVmlVxloEMkQI1TwtGuMIKLOPNgrkQdLEaxU
```

The output is formatted and coloured json.

## Installation
Requires zig v0.16.

```
$ zig build --release=fast

$ cp ./zig-out/bin/jwd ~/.local/bin/
```

## Todo
- [ ] Verify signing:
- [x] Parse exp/iat timestamp:
- [x] Syntax highlight

