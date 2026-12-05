const std = @import("std");

const BUFFSIZE = 5; //4 digit max +1 for append

const Operation = enum {
    append,
    multiply,
    divide,
    replace,
    octal,
    backspace,
};

// would it be worth complicating the number to avoid string parsing?
// should implement non recursive BFS search first see how much faster that is
// const DisplayNum = [5]u4;

const NumMap = std.AutoHashMap(u64, u0);

const Button = struct {
    op: Operation = .append,
    a: u64 = 0,
    b: u64 = 0,

    fn press(self: Button, num: u64) !u64 {
        return switch (self.op) {
            .append => try append(num, self.a),
            .multiply => num * self.a,
            .divide => num / self.a,
            .replace => try replace(num, self.a, self.b),
            .octal => try octal(num),
            .backspace => try backspace(num),
        };
    }

    fn append(num: u64, a: u64) !u64 {
        if (num == 0) return a;
        var buf: [BUFFSIZE]u8 = undefined;
        const str = try std.fmt.bufPrint(&buf, "{d}{d}", .{ num, a });
        return try std.fmt.parseInt(u64, str, 10);
    }

    fn replace(num: u64, a: u64, b: u64) !u64 {
        var buf: [BUFFSIZE]u8 = undefined;
        const str = try std.fmt.bufPrint(&buf, "{d}", .{num});
        for (str) |*char| {
            if (char.* - '0' == a) char.* = @as(u8, @intCast(b)) + '0';
        }
        return try std.fmt.parseInt(u64, str, 10);
    }

    fn octal(num: u64) !u64 {
        var buf: [BUFFSIZE]u8 = undefined;
        const str = try std.fmt.bufPrint(&buf, "{o}", .{num});
        return try std.fmt.parseInt(u64, str, 10);
    }

    fn backspace(num: u64) !u64 {
        var buf: [BUFFSIZE]u8 = undefined;
        const str = try std.fmt.bufPrint(&buf, "{d}", .{
            num,
        });
        if (str.len <= 1) return 0;
        return try std.fmt.parseInt(u64, str[0 .. str.len - 1], 10);
    }
};

fn parse_buttons(allocator: std.mem.Allocator, text: []const u8) ![]const Button {
    var buttons: std.ArrayList(Button) = .empty;
    errdefer buttons.deinit(allocator);

    var it = std.mem.tokenizeAny(u8, text, "[] "); // very convenient itterator I like it

    while (it.next()) |token| {
        var curr_button: Button = .{};
        // very lazy parsing
        if (token.len == 1) {
            curr_button.op = .append;
            curr_button.a = token[0] - '0';
        } else if (token[0] == '*') {
            curr_button.op = .multiply;
            curr_button.a = token[1] - '0';
        } else if (token[0] == '/') {
            curr_button.op = .divide;
            curr_button.a = token[1] - '0';
        } else if (token[1] == '-') {
            curr_button.op = .replace;
            curr_button.a = token[0] - '0';
            curr_button.b = token[3] - '0';
        } else if (token[0] == 'o') {
            curr_button.op = .octal;
        } else {
            curr_button.op = .backspace;
        }
        try buttons.append(allocator, curr_button);
    }

    return buttons.toOwnedSlice(allocator);
}

fn recursive_buttons(num: u64, buttons: []const Button, nums_seen: *NumMap) !void {
    for (buttons) |button| {
        const new_num: u64 = try button.press(num);
        if (new_num == num or new_num > 9999 or nums_seen.contains(new_num)) {
            continue;
        } else {
            try nums_seen.put(new_num, 0);
            try recursive_buttons(new_num, buttons, nums_seen);
        }
    }
}

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var nums_seen: NumMap = .init(allocator);
    defer nums_seen.deinit();

    const buttons = try parse_buttons(allocator, input);
    defer allocator.free(buttons);

    try recursive_buttons(0, buttons, &nums_seen);

    var sum: u64 = 0;
    var it = nums_seen.iterator();
    while (it.next()) |entry| {
        sum += entry.key_ptr.*;
    }

    return sum;
}

test "day5 Ex" {
    try test_day_string(35332647, "[9] [*9] [/2] [1->9] [oct] [bksp]");
}

test "day5 real" {
    try test_day_path(40091834, "Input/day5.txt");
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
