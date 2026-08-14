# jwd
Simple CLI tool to decode JWTs written in zig.

## Usage
```
# Decode
jwd eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMiwicm9sZXMiOlsicmVhZCIsIndyaXRlIl19.5V5S32RkVmlVxloEMkQI1TwtGuMIKLOPNgrkQdLEaxU

# Decode and verify signature (Not implemented yet)
jwd --secret a-string-secret-at-least-256-bits-long eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMiwicm9sZXMiOlsicmVhZCIsIndyaXRlIl19.5V5S32RkVmlVxloEMkQI1TwtGuMIKLOPNgrkQdLEaxU
```

The output is formatted and coloured json.
<img width="696" height="405" alt="Screenshot 2026-08-14 at 14 47 06" src="https://github.com/user-attachments/assets/f8fbda94-a369-473e-9070-51b18ce3b313" />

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

