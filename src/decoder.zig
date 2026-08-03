const std = @import("std");
const Allocator = std.mem.Allocator;
const Arena = std.heap.ArenaAllocator;
const Io = std.Io;
const json = std.json;

const base64Decoder = std.base64.Base64Decoder.init(std.base64.url_safe_alphabet_chars, null);
const jsonFormatter = std.json.Formatter(u8);

// This function expects arena allocator
pub fn decode(jwt: []const u8, allocator: Allocator, writer: *Io.Writer) !void {
    try writer.print("Decoding:\n{s}\n\n", .{jwt});

    var itr = std.mem.tokenizeSequence(u8, jwt, ".");

    const header = itr.next() orelse return error.InvalidJwt;

    try writer.print("\n===Header===\n\n", .{});
    try print_base64_json(header, allocator, writer);

    const payload = itr.next() orelse return error.InvalidJwt;

    try writer.print("\n===Payload===\n\n", .{});
    try print_base64_json(payload, allocator, writer);
}

fn print_base64_json(base64_str: []const u8, allocator: Allocator, writer: *Io.Writer) !void {
    var stringify: json.Stringify = .{ .writer = writer, .options = .{ .whitespace = .indent_2 } };

    const decoded_len = try base64Decoder.calcSizeForSlice(base64_str);
    const decoded = try allocator.alloc(u8, decoded_len);

    try base64Decoder.decode(decoded, base64_str);

    const parsed = try std.json.parseFromSliceLeaky(std.json.Value, allocator, decoded, .{});

    try stringify.write(parsed);
    try writer.print("\n", .{});
}

test "test" {
    const jwt = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiYWRtaW4iOnRydWUsImlhdCI6MTUxNjIzOTAyMn0.KMUFsIDTnFmyG3nMiGM6H9FNFUROf3wh7SmqJp-QV30";

    var out_buf: [2056]u8 = undefined;
    var out: Io.Writer = .fixed(&out_buf);
    // var stdout = std.Io.File.stdout().writer(std.testing.io, &buf);

    var arena = Arena.init(std.testing.allocator);
    defer arena.deinit();
    try decode(jwt, arena.allocator(), &out);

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
        \\  "iat": 1516239022
        \\}
        \\
    , out.buffered());
}
