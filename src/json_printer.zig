const std = @import("std");
const Allocator = std.mem.Allocator;
const Arena = std.heap.ArenaAllocator;
const Io = std.Io;
const json = std.json;

const indent_buf = " " ** 256;

var color_reset: []const u8 = "\x1b[0m";
var color_green: []const u8 = "\x1b[32m";
var color_blue: []const u8 = "\x1b[34m";
var color_yellow: []const u8 = "\x1b[33m";

const State = enum { array, object };

pub fn print(
    json_str: []const u8,
    color: bool,
    allocator: Allocator,
    writer: *Io.Writer,
) !void {
    if (!color) {
        color_reset = "";
        color_green = "";
        color_blue = "";
        color_yellow = "";
    }

    const parsed = try json.parseFromSliceLeaky(std.json.Value, allocator, json_str, .{});

    try print_value(parsed, color, writer, 0);
}

fn print_value(value: json.Value, color: bool, writer: *Io.Writer, indent: usize) Io.Writer.Error!void {
    switch (value) {
        .object => |obj| try print_obj(obj, color, writer, indent),
        .string => |str| try writer.print("{s}\"{s}\"{s}", .{ color_green, str, color_reset }),
        .integer => |integer| try writer.print("{s}{d}{s}", .{ color_blue, integer, color_reset }),
        .float => |float| try writer.print("{s}{d}{s}", .{ color_blue, float, color_reset }),
        .bool => |boolean| try writer.print("{s}{}{s}", .{ color_yellow, boolean, color_reset }),
        .array => |ary| try print_array(ary, color, writer, indent),
        else => |els| try writer.print("{s}", .{@tagName(els)}),
    }
}

fn print_obj(obj: json.ObjectMap, color: bool, writer: *Io.Writer, indent: usize) Io.Writer.Error!void {
    const idt = indent_buf[0 .. indent * 2];
    const idt_inner = indent_buf[0 .. (indent + 1) * 2];

    try writer.print("{s}{{\n", .{idt});

    const len = obj.entries.len;
    var count: usize = 0;

    for (obj.keys()) |key| {
        try writer.print("{s}\"{s}\": ", .{ idt_inner, key });
        try print_value(obj.get(key).?, color, writer, indent + 1);

        if (std.mem.eql(u8, key, "iat") or std.mem.eql(u8, key, "exp")) {
            // parse timestamp
            const timestamp: u64 = @intCast(obj.get(key).?.integer);
            var parsed: [19]u8 = undefined;

            try parse_timestamp(timestamp, &parsed);

            try writer.print(" >> {s}{s}{s}", .{ color_blue, parsed, color_reset });
        }

        if (count == len - 1) {
            try writer.print("\n", .{});
        } else {
            try writer.print(",\n", .{});
        }

        count += 1;
    }

    try writer.print("{s}}}", .{idt});
}

fn print_array(ary: json.Array, color: bool, writer: *Io.Writer, indent: usize) Io.Writer.Error!void {
    const idt = indent_buf[0 .. indent * 2];
    const idt_inner = indent_buf[0 .. (indent + 1) * 2];

    try writer.print("{s}[\n", .{idt});

    const len = ary.items.len;
    var count: usize = 0;

    for (ary.items) |item| {
        try writer.print("{s}", .{idt_inner});
        try print_value(item, color, writer, indent + 1);

        if (count == len - 1) {
            try writer.print("\n", .{});
        } else {
            try writer.print(",\n", .{});
        }

        count += 1;
    }

    try writer.print("{s}]", .{idt});
}

fn parse_timestamp(timestamp: u64, out: *[19]u8) !void {
    const epoch_seconds = std.time.epoch.EpochSeconds{ .secs = timestamp };
    const epoch_day = epoch_seconds.getEpochDay();
    const day_seconds = epoch_seconds.getDaySeconds();
    const year_day = epoch_day.calculateYearDay();

    var w = Io.Writer.fixed(out);

    try w.print("{d:0>4}-{d:0>2}-{d:0>2}T{d:0>2}:{d:0>2}:{d:0>2}", .{ year_day.year, year_day.calculateMonthDay().month.numeric(), year_day.calculateMonthDay().day_index, day_seconds.getHoursIntoDay(), day_seconds.getMinutesIntoHour(), day_seconds.getSecondsIntoMinute() });

    try w.flush();
}

test print {
    var out_buf: [2056]u8 = undefined;
    var out: Io.Writer = .fixed(&out_buf);

    const json_str =
        \\ {
        \\ "str": "test",
        \\ "num": 12345,
        \\ "bool": true,
        \\ "float": 12.3,
        \\ "iat": 1516239022,
        \\ "exp": 1516239022,
        \\ "ary": [
        \\     1,
        \\     2,
        \\     3
        \\   ],
        \\ "obj": {
        \\     "key1": "value1",
        \\     "key2": "value2"
        \\   }
        \\ }
    ;

    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);

    defer arena.deinit();

    try print(json_str, false, arena.allocator(), &out);

    const expected =
        \\{
        \\  "str": "test",
        \\  "num": 12345,
        \\  "bool": true,
        \\  "float": 12.3,
        \\  "iat": 1516239022 >> 2018-01-17T01:30:22,
        \\  "exp": 1516239022 >> 2018-01-17T01:30:22,
        \\  "ary":   [
        \\    1,
        \\    2,
        \\    3
        \\  ],
        \\  "obj":   {
        \\    "key1": "value1",
        \\    "key2": "value2"
        \\  }
        \\}
    ;

    try std.testing.expectEqualStrings(expected, out.buffered());
}

test parse_timestamp {
    const timestamp = 1516239022;
    var out: [19]u8 = undefined;

    try parse_timestamp(timestamp, &out);

    try std.testing.expectEqualStrings("2018-01-17T01:30:22", &out);
}
