const std = @import("std");

const NumCount = struct {
    num: u64 = 0,
    count: u64 = 0,
};

pub fn solve(allocator: std.mem.Allocator, input: []const []const u8) !u64 {
    var counts: std.ArrayList(NumCount) = .empty;
    defer counts.deinit(allocator);

    for (input) |line| {
        const num = try std.fmt.parseInt(u64, line, 10);

        var isMissing: bool = true;
        for (counts.items) |*count| { //should try hashmap here would probs be much better
            if (count.num == num) {
                isMissing = false;
                count.count += 1;
                break;
            }
        }

        if (isMissing or counts.items.len == 0) {
            try counts.append(allocator, .{ .num = num, .count = 1 });
        }
    }

    var biggest: [3]NumCount = undefined;
    for (&biggest) |*big| {
        big.* = .{ .num = 0, .count = std.math.maxInt(u64) };
    }

    for (counts.items) |count| {
        compare(&biggest, count);
    }

    return biggest[0].num * biggest[1].num * biggest[2].num;
}

fn compare(current: *[3]NumCount, new: NumCount) void {
    var holder: NumCount = new;

    for (current) |*val| {
        if (holder.count <= val.*.count) {
            std.mem.swap(NumCount, val, &holder);
        }
    }
}

test "day1 Ex" {
    try test_day_string(193050,
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    );
}

test "day1 real" {
    try test_day_path(36672000, "Input/day1.txt");
}

const my = @import("my_tools.zig");

fn test_day_string(expected: u64, text: []const u8) !void {
    var allocator = std.testing.allocator;
    const input = try my.line_splitter(allocator, text);
    defer {
        for (input) |item| {
            allocator.free(item);
        }
        allocator.free(input);
    }
    const result = try solve(allocator, input);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: u64, path: []const u8) !void {
    var allocator = std.testing.allocator;
    const input = try my.line_reader(allocator, std.testing.io, 1024, path);
    defer {
        for (input) |item| {
            allocator.free(item);
        }
        allocator.free(input);
    }
    const result = try solve(allocator, input);
    try std.testing.expectEqual(expected, result);
}
