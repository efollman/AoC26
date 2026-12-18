//part1 finished p2 UNIFINISHED
//  only need to figure out an algorithm to determine string (pattern based) num is now way to long to resonably step through or hold in mem;
// some triangle number bullsht need to figure out which step and index this position came from
// recursively work back to original string for each letter to build password
// not sure if 0 index or 1 index will be easier to reason with

const std = @import("std");

const Allocator = std.mem.Allocator;

const InputErr = error{Invalid};

const PasswordParams = struct {
    seed: []const u8,
    start: u64 = 0,
    length: u64 = 0,

    const Self = @This();

    pub fn init(allocator: Allocator, seed: []const u8) !Self {
        return .{
            .seed = try allocator.dupe(u8, seed),
        };
    }

    pub fn deinit(self: Self, allocator: Allocator) void {
        allocator.free(self.seed);
    }

    pub fn replace_seed(self: *Self, allocator: Allocator, newseed: []const u8) !void {
        allocator.free(self.seed);
        self.seed = try allocator.dupe(u8, newseed);
    }
};

fn parse_input(allocator: Allocator, input: []const u8) !PasswordParams {
    var params: PasswordParams = try .init(allocator, "");
    errdefer params.deinit(allocator);

    var lines = std.mem.splitScalar(u8, input, '\n');
    while (lines.next()) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r"); // Strip trailing '\r' if handling Windows (CRLF) line endings
        var it = std.mem.tokenizeScalar(u8, line, ':');
        if (line.len == 0) continue;

        while (it.next()) |token| {
            const token2 = std.mem.trim(u8, it.next() orelse return InputErr.Invalid, " ");
            if (std.mem.eql(u8, token, "Seed")) {
                try params.replace_seed(allocator, token2);
            } else if (std.mem.eql(u8, token, "Password start")) {
                params.start = try std.fmt.parseInt(u64, token2, 10) - 1; // make it 0 indexed so i dont have to add wrinkles to my brain
            } else if (std.mem.eql(u8, token, "Password length")) {
                params.length = try std.fmt.parseInt(u64, token2, 10);
            } else return InputErr.Invalid;
        }
    }

    return params;
}

fn hash_pass(allocator: Allocator, params: PasswordParams) ![]const u8 {
    var string: std.ArrayList(u8) = .empty;
    defer string.deinit(allocator);
    try string.appendSlice(allocator, params.seed);

    var step: u64 = 0;

    while (string.items.len < (params.start + params.length)) : (step += 1) {
        const start = step;
        const len = step + 1;
        const end = start + len - 1;
        if (end >= string.items.len) return error{StepCollidesWithEnd}.StepCollidesWithEnd;

        const substring = string.items[start .. end + 1];
        var it = std.mem.reverseIterator(substring);
        while (it.next()) |char| {
            try string.append(allocator, char);
        }
    }

    const password = try allocator.dupe(u8, string.items[params.start .. params.start + params.length]);
    errdefer allocator.free(password);

    return password;
}

pub fn solve(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    const params = try parse_input(allocator, input);
    defer params.deinit(allocator);

    const password = try hash_pass(allocator, params);
    errdefer allocator.free(password);

    return password;
}

test "day8 Ex" {
    try test_day_string("dceacbed",
        \\Seed: abcde
        \\Password start: 60
        \\Password length: 8
    );
}

// test "day8 real" {
//     try test_day_path(0, "Input/day8.txt");
// }

fn test_day_string(expected: []const u8, text: []const u8) !void {
    const result = try solve(std.testing.allocator, text);
    defer std.testing.allocator.free(result);
    try std.testing.expectEqualStrings(expected, result);
}

fn test_day_path(expected: []const u8, path: []const u8) !void {
    const allocator = std.testing.allocator;
    const input = try std.Io.Dir.cwd().readFileAlloc(
        std.testing.io,
        path,
        allocator,
        .unlimited,
    );
    defer allocator.free(input);
    const result = try solve(allocator, input);
    defer allocator.free(result);
    try std.testing.expectEqualStrings(expected, result);
}
