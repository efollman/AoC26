// honestly feels like it could be 5-10x faster, i think there is probably a way of
// avoiding sorting on every loop and instead insuring new instructions get added in order or something?
const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

const OpType = enum {
    add,
    sub,
};

const CondType = enum {
    greater_than,
    less_than,
};

const Op = struct {
    op_type: OpType = .add,
    num: i64 = 0,
    conditional: bool = false,
    condition_type: CondType = .greater_than,
    condition_num: i64 = 0,
};

const Range = struct {
    low: i64 = std.math.minInt(i64),
    high: i64 = std.math.maxInt(i64),
};

fn parse_input(allocator: Allocator, input: []const u8) ![]Op {
    var ops: std.ArrayList(Op) = .empty;
    errdefer ops.deinit(allocator);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        if (line.len == 0) continue;
        var it = std.mem.tokenizeScalar(u8, line, ' ');

        var curr_op: Op = .{};

        var tokeni: usize = 0;
        while (it.next()) |token| : (tokeni += 1) {
            if (tokeni == 2) {
                if (std.mem.eql(u8, token, "acc")) {
                    curr_op.op_type = .add;
                } else {
                    curr_op.op_type = .sub;
                    curr_op.num = try std.fmt.parseInt(i64, token, 10);
                }
                tokeni += 1;
            }
            if (tokeni == 5 and curr_op.op_type == .add) {
                curr_op.num = try std.fmt.parseInt(i64, token, 10);
            }
            if (tokeni == 8) {
                curr_op.conditional = true;
                if (token[0] == '>') {
                    curr_op.condition_type = .greater_than;
                } else if (token[0] == '<') {
                    curr_op.condition_type = .less_than;
                }
            }
            if (tokeni == 9) {
                curr_op.condition_num = try std.fmt.parseInt(i64, token, 10);
            }
        }
        try ops.append(allocator, curr_op);
    }

    return try ops.toOwnedSlice(allocator);
}

// fn run_program(ops: []const Op, start: i64) i64 {
//     var acc: i64 = start;
//     for (ops) |op| {
//         std.debug.print("{d}\n", .{acc});
//         if (op.conditional) {
//             switch (op.condition_type) {
//                 .greater_than => if (acc <= op.condition_num) continue,
//                 .less_than => if (acc >= op.condition_num) continue,
//             }
//         }
//         switch (op.op_type) {
//             .add => acc += op.num,
//             .sub => acc = op.num - acc,
//         }
//     }
//     return acc;
// }

// NIGHTMARE NIGHTMARE NIGHTMARE (this one sucked to debug due to a small bug)
fn reverse_run(allocator: Allocator, ops: []const Op, goal: i64) ![]Range {
    var ranges: std.ArrayList(Range) = .empty;
    errdefer ranges.deinit(allocator);
    var next_ranges: std.ArrayList(Range) = .empty;
    defer next_ranges.deinit(allocator);

    try ranges.append(allocator, .{ .low = goal, .high = goal });

    var i = ops.len;

    while (i > 0) {
        i -= 1;
        const op = ops[i];

        next_ranges.clearRetainingCapacity();

        for (ranges.items) |range| {
            var moved = switch (op.op_type) {
                .add => Range{ .low = range.low - op.num, .high = range.high - op.num },
                .sub => Range{ .low = op.num - range.high, .high = op.num - range.low },
            };

            if (!op.conditional) {
                try next_ranges.append(allocator, moved);
                continue;
            }

            switch (op.condition_type) {
                .greater_than => {
                    if (moved.high > op.condition_num) {
                        moved.low = @max(moved.low, op.condition_num + 1);
                        try next_ranges.append(allocator, moved);
                    }
                    if (range.low <= op.condition_num) {
                        try next_ranges.append(allocator, .{
                            .low = range.low,
                            .high = @min(range.high, op.condition_num),
                        });
                    }
                },
                .less_than => {
                    if (moved.low < op.condition_num) {
                        moved.high = @min(moved.high, op.condition_num - 1);
                        try next_ranges.append(allocator, moved);
                    }
                    if (range.high >= op.condition_num) {
                        try next_ranges.append(allocator, .{
                            .low = @max(range.low, op.condition_num),
                            .high = range.high,
                        });
                    }
                },
            }
        }

        combine_ranges(&next_ranges);
        std.mem.swap(std.ArrayList(Range), &ranges, &next_ranges);
    }

    return try ranges.toOwnedSlice(allocator);
}

fn combine_ranges(ranges: *std.ArrayList(Range)) void {
    if (ranges.items.len <= 1) return;

    std.mem.sort(Range, ranges.items, {}, rangeLessThanFn);

    var write: usize = 0;
    for (ranges.items[1..]) |next| {
        const curr = &ranges.items[write];
        if (next.low <= curr.high + 1) {
            curr.high = @max(curr.high, next.high);
        } else {
            write += 1;
            ranges.items[write] = next;
        }
    }
    ranges.shrinkRetainingCapacity(write + 1);
}

fn rangeLessThanFn(_: void, range1: Range, range2: Range) bool {
    return range1.low < range2.low;
}

pub fn solve(allocator: Allocator, input: []const u8) !u64 {
    const ops = try parse_input(allocator, input);
    defer allocator.free(ops);

    const ranges = try reverse_run(allocator, ops, 2026);
    defer allocator.free(ranges);

    var num_ids: u64 = 0;
    for (ranges) |range| {
        num_ids += @intCast(range.high - range.low + 1);
    }

    return num_ids;
}

test "day11 Ex" {
    try test_day_string(40,
        \\acc = acc + 48 if acc < 460
        \\acc = 1538 - acc
        \\acc = 2109 - acc if acc > 1055
        \\acc = acc + 513
        \\acc = acc + -8 if acc > 1554
        \\acc = 3937 - acc
        \\acc = 4773 - acc if acc > 2385
        \\acc = acc + 1 if acc > 2380
        \\acc = 4765 - acc if acc < 2382
        \\acc = acc + -1 if acc < 2384
        \\acc = 4769 - acc if acc < 2385
        \\acc = acc + -359
    );
}

test "day11 real" {
    try test_day_path(131253307259968, "Input/day11.txt");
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
