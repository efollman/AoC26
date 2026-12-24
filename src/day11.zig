// part 1 done, part 2 is ... probematic
// need to make a Range type, should be able to work backwords, will need to be a list as it will progressively split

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

fn run_program(ops: []const Op, start: i64) i64 {
    var acc: i64 = start;
    for (ops) |op| {
        if (op.conditional) {
            switch (op.condition_type) {
                .greater_than => if (acc <= op.condition_num) continue,
                .less_than => if (acc >= op.condition_num) continue,
            }
        }
        switch (op.op_type) {
            .add => acc += op.num,
            .sub => acc = op.num - acc,
        }
    }
    return acc;
}

pub fn solve(allocator: Allocator, input: []const u8) !i64 {
    const ops = try parse_input(allocator, input);
    defer allocator.free(ops);

    const location_id = run_program(ops, 2026);
    return location_id;
}

test "day11 Ex" {
    try test_day_string(3545,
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
    try test_day_path(8664832, "Input/day11.txt");
}

fn test_day_string(expected: i64, text: []const u8) !void {
    const result = try solve(std.testing.allocator, text);
    try std.testing.expectEqual(expected, result);
}

fn test_day_path(expected: i64, path: []const u8) !void {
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
