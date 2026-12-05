const std = @import("std");

const BUFFSIZE = 5; //4 digit max +1 for append

fn append(num: u64, a: u64) !u64 {
    if (num == 0) return a;
    var buf: [BUFFSIZE]u8 = undefined;
    const str = try std.fmt.bufPrint(&buf, "{d}{d}", .{ num, a });
    return try std.fmt.parseInt(u64, str, 10);
}

fn multiply(num: u64, a: u64) u64 {
    return num * a;
}

fn divide(num: u64, a: u64) u64 {
    return num / a; // assuming integer divide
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
    const str = try std.fmt.bufPrint(&buf, "{o}", .{
        num,
    });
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

const Operation = enum {
    append,
    multiply,
    divide,
    replace,
    octal,
    backspace,
};

const Button = struct {
    op: Operation = .append,
    a: u64 = 0,
    b: u64 = 0,
};

fn parse_buttons(allocator: std.mem.Allocator, text: []const u8) ![]const Button {
    var buttons: std.ArrayList(Button) = .empty;
    errdefer buttons.deinit(allocator);

    var it = std.mem.tokenizeAny(u8, text, "[] ");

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
        } else if (std.ascii.isDigit(token[0])) {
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

fn press_button(num: u64, button: Button) !u64 {
    return switch (button.op) {
        .append => try append(num, button.a),
        .multiply => multiply(num, button.a),
        .divide => divide(num, button.a),
        .replace => try replace(num, button.a, button.b),
        .octal => try octal(num),
        .backspace => try backspace(num),
    };
}

fn recursive_buttons(num: u64, buttons: []const Button, map: *std.AutoHashMap(u64, u0)) !void {
    for (buttons) |button| {
        const new_num: u64 = try press_button(num, button);
        if (new_num == num or new_num > 9999 or map.contains(new_num)) {
            continue;
        } else {
            try map.put(new_num, 0);
            try recursive_buttons(new_num, buttons, map);
        }
    }
}

pub fn solve(allocator: std.mem.Allocator, input: []const u8) !u64 {
    var numbers: std.AutoHashMap(u64, u0) = .init(allocator);
    defer numbers.deinit();

    const buttons = try parse_buttons(allocator, input);
    defer allocator.free(buttons);

    try recursive_buttons(0, buttons, &numbers);

    var sum_of_nums: u64 = 0;

    var it = numbers.iterator();
    while (it.next()) |entry| {
        sum_of_nums += entry.key_ptr.*;
    }

    return sum_of_nums;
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
