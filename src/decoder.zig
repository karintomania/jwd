const std = @import("std");
const Allocator = std.mem.Allocator;
const Arena = std.heap.ArenaAllocator;
const Io = std.Io;
const json = std.json;
const json_printer = @import("json_printer.zig");

const base64Decoder = std.base64.Base64Decoder.init(std.base64.url_safe_alphabet_chars, null);
const base64Encoder = std.base64.Base64Encoder.init(std.base64.url_safe_alphabet_chars, null);
const jsonFormatter = std.json.Formatter(u8);

const HmacSha256 = std.crypto.auth.hmac.sha2.HmacSha256;

// This function expects arena allocator
pub fn decode(
    jwt: []const u8,
    color: bool,
    allocator: Allocator,
    writer: *Io.Writer,
) !void {
    var itr = std.mem.tokenizeSequence(u8, jwt, ".");

    const header = itr.next() orelse return error.InvalidJwt;

    try writer.print("\n===Header===\n\n", .{});
    try print_base64_json(header, color, allocator, writer);

    const payload = itr.next() orelse return error.InvalidJwt;

    try writer.print("\n===Payload===\n\n", .{});
    try print_base64_json(payload, color, allocator, writer);
}

fn verify_hs256(
    header: []const u8,
    payload: []const u8,
    secret: []const u8,
    signature: []const u8,
    allocator: Allocator,
) !bool {
    var data_buf: [2048]u8 = undefined;

    const data = try std.fmt.bufPrint(&data_buf, "{s}.{s}", .{ header, payload });

    var raw_signature: [HmacSha256.mac_length]u8 = undefined;

    HmacSha256.create(&raw_signature, data, secret);

    const len = base64Encoder.calcSize(HmacSha256.mac_length);
    const encode_buf = try allocator.alloc(u8, len);

    const encoded_signature = base64Encoder.encode(encode_buf, &raw_signature);

    return std.mem.eql(u8, signature, encoded_signature);
}

fn print_base64_json(
    base64_str: []const u8,
    color: bool,
    allocator: Allocator,
    writer: *Io.Writer,
) !void {
    const decoded_len = try base64Decoder.calcSizeForSlice(base64_str);
    const decoded = try allocator.alloc(u8, decoded_len);

    try base64Decoder.decode(decoded, base64_str);

    try json_printer.print(decoded, color, allocator, writer);
    try writer.print("\n", .{});
}

test "test" {
    const jwt = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMn0.KMUFsIDTnFmyG3nMiGM6H9FNFUROf3wh7SmqJp-QV30";

    var out_buf: [2056]u8 = undefined;
    var out: Io.Writer = .fixed(&out_buf);
    // var stdout = std.Io.File.stdout().writer(std.testing.io, &buf);

    var arena = Arena.init(std.testing.allocator);
    defer arena.deinit();
    try decode(jwt, false, arena.allocator(), &out);

    try std.testing.expectEqualStrings(
        \\
        \\===Header===
        \\
        \\{
        \\  "alg": "HS256",
        \\  "typ": "JWT"
        \\}
        \\
        \\===Payload===
        \\
        \\{
        \\  "sub": "1234567890",
        \\  "name": "John Doe",
        \\  "admin": true,
        \\  "iat": 1516239022 >> 2018-01-17T01:30:22
        \\}
        \\
    , out.buffered());
}

test "verify_hs256" {
    var arena = Arena.init(std.testing.allocator);
    defer arena.deinit();

    const header = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9";
    const payload = "eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMn0";
    const secret = "a-string-secret-at-least-256-bits-long";
    const signature = "KMUFsIDTnFmyG3nMiGM6H9FNFUROf3wh7SmqJp-QV30";

    const result = try verify_hs256(header, payload, secret, signature, arena.allocator());
    try std.testing.expect(result);
}
