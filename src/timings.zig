const std = @import("std");

const file_path = "fastest_runtimes.txt";

pub fn recordBestTime(allocator: std.mem.Allocator, io: std.Io, elapsed_ns: u64, day: u8) !void {
    const cwd = std.Io.Dir.cwd();
    const contents = cwd.readFileAlloc(io, file_path, allocator, .unlimited) catch |err| switch (err) {
        error.FileNotFound => null,
        else => return err,
    };
    defer if (contents) |bytes| allocator.free(bytes);

    const updated = try updateText(allocator, contents orelse "", elapsed_ns, day);
    defer allocator.free(updated);
    try cwd.writeFile(io, .{ .sub_path = file_path, .data = updated });
}

fn updateText(allocator: std.mem.Allocator, contents: []const u8, elapsed_ns: u64, day: u8) ![]u8 {
    var output: std.ArrayList(u8) = .empty;
    errdefer output.deinit(allocator);

    var found = false;
    var lines = std.mem.splitScalar(u8, contents, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trim(u8, raw_line, " \t\r");
        if (line.len == 0) continue;

        const colon = std.mem.indexOfScalar(u8, line, ':') orelse return error.InvalidRuntimeFile;
        const label = line[0..colon];
        if (!std.mem.startsWith(u8, label, "day")) return error.InvalidRuntimeFile;
        const row_day = std.fmt.parseInt(u8, label[3..], 10) catch return error.InvalidRuntimeFile;
        const row_time = try parseTime(std.mem.trim(u8, line[colon + 1 ..], " \t"));
        if (row_day == day) {
            if (found) return error.DuplicateDay;
            found = true;
            try appendEntry(allocator, &output, day, @min(row_time, elapsed_ns));
        } else {
            try appendEntry(allocator, &output, row_day, row_time);
        }
    }

    if (!found) try appendEntry(allocator, &output, day, elapsed_ns);
    return try output.toOwnedSlice(allocator);
}

fn parseTime(value: []const u8) !u64 {
    const open = std.mem.lastIndexOfScalar(u8, value, '(') orelse return error.InvalidRuntimeFile;
    const display = std.mem.trim(u8, value[0..open], " \t");
    if (!std.mem.endsWith(u8, display, " ms") or !std.mem.endsWith(u8, value, " ns)")) {
        return error.InvalidRuntimeFile;
    }
    _ = std.fmt.parseFloat(f64, display[0 .. display.len - 3]) catch return error.InvalidRuntimeFile;
    return std.fmt.parseInt(u64, value[open + 1 .. value.len - 4], 10) catch error.InvalidRuntimeFile;
}

fn appendEntry(allocator: std.mem.Allocator, output: *std.ArrayList(u8), day: u8, elapsed_ns: u64) !void {
    const line = try std.fmt.allocPrint(
        allocator,
        "day{d}: {d:.3} ms ({d} ns)\n",
        .{ day, @as(f64, @floatFromInt(elapsed_ns)) / @as(f64, @floatFromInt(std.time.ns_per_ms)), elapsed_ns },
    );
    defer allocator.free(line);
    try output.appendSlice(allocator, line);
}

test "updates a day's minimum and keeps other entries" {
    const result = try updateText(std.testing.allocator, "day2: 1.250 ms (1250000 ns)\n", 500_000, 1);
    defer std.testing.allocator.free(result);
    try std.testing.expectEqualStrings(
        "day2: 1.250 ms (1250000 ns)\nday1: 0.500 ms (500000 ns)\n",
        result,
    );
    const faster = try updateText(std.testing.allocator, "day1: 1.000 ms (1000000 ns)\n", 500_000, 1);
    defer std.testing.allocator.free(faster);
    try std.testing.expectEqualStrings("day1: 0.500 ms (500000 ns)\n", faster);

    const slower = try updateText(std.testing.allocator, "day1: 0.500 ms (500000 ns)\n", 900_000, 1);
    defer std.testing.allocator.free(slower);
    try std.testing.expectEqualStrings("day1: 0.500 ms (500000 ns)\n", slower);
}
