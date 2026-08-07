# jwtio
Simple CLI tool to decode JWTs.

## Usage
```
# Decode
jwtio eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMn0.KMUFsIDTnFmyG3nMiGM6H9FNFUROf3wh7SmqJp-QV30

# Decode and verify signature (Not implemented yet)
jwtio --secret a-string-secret-at-least-256-bits-long eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMn0.KMUFsIDTnFmyG3nMiGM6H9FNFUROf3wh7SmqJp-QV30
```

## Installation
Requires zig v0.16.

```
$ zig build --release=fast

$ cp ./zig-out/bin/jwtio ~/.local/bin/
```

## Todo
- [ ] Verify signing:
- [x] Parse exp/iat timestamp:
- [x] Syntax highlight

