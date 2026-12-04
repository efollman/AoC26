const std = @import("std");

const Color = enum {
    orange,
    yellow,
    green,
    blue,
    violet,
    red,
};

pub fn solve(input: []const u8) u64 {
    var color_counts: [6]u64 = @splat(0);

    for (input) |char| {
        var color: Color = undefined;
        color = switch (char) {
            'o' => .orange,
            'y' => .yellow,
            'g' => .green,
            'b' => .blue,
            'v' => .violet,
            'r' => .red,
            else => continue,
        };

        color_counts[@backingInt(color)] += 1;
    }

    var distance: u64 = 0;
    var curr_color: Color = .red;

    var i: usize = color_counts.len;
    while (i > 0) {
        i -= 1;
        if (color_counts[i] != 0) {
            // this started hurting the brain, it works, it just assumes the wraparound math as its gauranteed because of how we are itterating.
            const diff: u64 = i + 6 - @backingInt(curr_color);
            distance += ((color_counts[i] - 1) * 6) + diff;
            curr_color = @fromBackingInt(@intCast(i));
        }
    }

    return distance;
}

test "day2 Ex 1" {
    try test_day_string(32, "rybryb");
}
test "day2 Ex 2" {
    try test_day_string(33, "vrvbvg");
}
test "day2 Ex 3" {
    try test_day_string(55, "groovyyoyo");
}
test "day2 Ex 4" {
    try test_day_string(103, "roygbvroygbvroygbv");
}

test "day2 real" {
    try test_day_path(5575, "Input/day2.txt");
}

fn test_day_string(expected: u64, text: []const u8) !void {
    const result = solve(text);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: u64, path: []const u8) !void {
    const allocator = std.testing.allocator;
    const input = try std.Io.Dir.cwd().readFileAlloc(
        std.testing.io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(input);
    const result = solve(input);
    try std.testing.expectEqual(expected, result);
}
