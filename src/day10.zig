// part 1 complete, no part 2.

// part 2 is obnoxius just like all the others in the back half, not too hard to find solution but will be hard to prove minimum
// best idea is to score every tile by distance, and gradient descent it to the end. i can think of several ways it could backtrack and loop though
// force to move at least one to new node (would need to parse nodes then)
// would probably need to also find a clever way to fuzz it to avoid local minima while maintaining minimum instructions somehow
const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

// this abstraction is pretty costly with allocation, we could be smart and avoid it. im not feeling smart today though, we leave this for later optimization.
fn make_charmats(allocator: Allocator, input: []const u8) ![][][]u8 {
    var linelist: std.ArrayList([]u8) = .empty;
    defer {
        for (linelist.items) |line| {
            allocator.free(line);
        }
        linelist.deinit(allocator);
    }

    var list_linelist: std.ArrayList([][]u8) = .empty;
    defer {
        for (list_linelist.items) |linelistl| {
            for (linelistl) |line| {
                allocator.free(line);
            }
            allocator.free(linelistl);
        }
        list_linelist.deinit(allocator);
    }

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) {
            try list_linelist.append(allocator, try allocator.dupe([]u8, linelist.items));
            linelist.clearRetainingCapacity();
            continue;
        }
        try linelist.append(allocator, try allocator.dupe(u8, line));
    }

    if (linelist.items.len > 0) try list_linelist.append(allocator, try linelist.toOwnedSlice(allocator));

    return try list_linelist.toOwnedSlice(allocator);
}

fn fill_maze(charMat: [][]u8) u64 {
    var len: u64 = 0;
    for (charMat, 0..) |line, i| {
        for (line, 0..) |char, j| {
            if (char == '@') {
                len += walk(charMat, i, j, 0);
            }
        }
    }
    // for (charMat) |line| {
    //     std.debug.print("{s}\n", .{line});
    // }
    // std.debug.print("\n", .{});
    return len;
}

fn walk(charMat: [][]u8, i: u64, j: u64, len: u64) u64 {
    //dont need bounds checking due to # border
    var lens: [4]u64 = @splat(std.math.maxInt(u64));

    var lensi: u64 = 0;

    for ([_]u64{ i - 1, i + 1, i, i }, [_]u64{ j, j, j - 1, j + 1 }) |newi, newj| {
        if (charMat[newi][newj] == 'S') {
            lens[lensi] = len + 1;
        } else if (charMat[newi][newj] == '.') {
            charMat[newi][newj] = 'X';
            lens[lensi] = walk(charMat, newi, newj, len + 1);
        }
        lensi += 1;
    }

    return @min(@min(lens[0], lens[1]), @min(lens[2], lens[3]));
}

pub fn solve(allocator: Allocator, input: []const u8) !u64 {
    const charMat_list = try make_charmats(allocator, input);
    defer {
        for (charMat_list) |charMat| {
            for (charMat) |line| {
                allocator.free(line);
            }
            allocator.free(charMat);
        }
        allocator.free(charMat_list);
    }

    var val: u64 = 1;
    for (charMat_list) |charMat| {
        val *= fill_maze(charMat);
    }

    return val;
}

test "day10 Ex" {
    try test_day_string(48384,
        \\###################
        \\#@#...#@....#@....#
        \\#.#.#.#.###.#.#####
        \\#...#.#.#.#.#.#...#
        \\#.#####.#.#.#.#.#.#
        \\#....S#...#S#...#S#
        \\###################
        \\
        \\#########################
        \\#@..#.#@....#@..#.#@....#
        \\#.###.#.#####.#.#.#####.#
        \\#.....#.#...#.#.#.#.#...#
        \\#####.#.#.###.###.#.#.###
        \\#....S#....S#....S#....S#
        \\#########################
        \\
        \\#########################
        \\#@..#...#@....#.#@......#
        \\#.#.#.#.#.#####.#.#.#####
        \\#.#...#.#.#.....#.#.....#
        \\#.#######.#.###.#.#####.#
        \\#...#...#.#...#.#.#...#.#
        \\#.#.#.###.###.#.#.###.#.#
        \\#.#....S#.....#S#...#..S#
        \\#########################
    );
}

test "day10 real" {
    try test_day_path(53528903680, "Input/day10.txt");
}

fn test_day_string(expected: u64, text: []const u8) !void {
    const result = try solve(std.testing.allocator, text);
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
    const result = try solve(allocator, input);
    try std.testing.expectEqual(expected, result);
}
