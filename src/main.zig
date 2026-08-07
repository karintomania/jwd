const std = @import("std");
const Io = std.Io;

const decoder = @import("decoder.zig");

pub fn main(init: std.process.Init) !void {
    const color = true;
    // This is appropriate for anything that lives as long as the process.
    const arena: std.mem.Allocator = init.arena.allocator();

    // In order to do I/O operations need an `Io` instance.
    const io = init.io;

    var stdout_buffer: [4096]u8 = undefined;
    var stdout_file_writer: Io.File.Writer = .init(.stdout(), io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    // Accessing command line arguments:
    const args = try init.minimal.args.toSlice(arena);

    if (args.len < 2) {
        try stdout_writer.print("jwt needs to be passed.\n", .{});
        try show_usage(stdout_writer);
        std.process.exit(1);
    }

    const jwt = args[1];

    try decoder.decode(jwt, color, arena, stdout_writer);

    try stdout_writer.flush();
}

fn show_usage(writer: *std.Io.Writer) !void {
    try writer.print("Usage: jwtio [jwt]\n", .{});
    try writer.flush();
}
