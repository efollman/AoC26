const std = @import("std");

const NumCount = struct{
    num: u64 = 0,
    count: u64 = 0,
    };

pub fn part1(allocator: std.mem.Allocator ,io: std.Io, path: []const u8) !u64 {
    var counts: std.ArrayList(NumCount) = .empty;
    defer counts.deinit(allocator);

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    // Buffer must be at least as large as the longest line + delimiter
    var file_buffer: [256]u8 = undefined;
    var reader = file.reader(io, &file_buffer);


    while (try reader.interface.takeDelimiter('\n')) |raw_line| {
        // Strip '\r' if reading Windows CRLF line endings
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        // std.debug.print("{s}\n", .{ line });
        const num = try std.fmt.parseInt(u64,line,10);

        var isMissing: bool = true;
        for (counts.items) |*count| {
            if (count.num == num) {
               isMissing = false;
              count.count += 1;
             break;
            }
        }

        if (isMissing or counts.items.len == 0) {
            try counts.append(allocator,.{.num = num, .count = 1});
        }


    }

    var biggest: [3]NumCount = undefined;
    for (&biggest) |*big| {
        big.* = .{.num = 0, .count = 0};
    }

    for (counts.items) |count| {
        compare(&biggest,count);
    }

    return biggest[0].num*biggest[1].num*biggest[2].num;
}

fn compare(current: *[3]NumCount, new: NumCount) void {
    var holder:NumCount = new;

    for (current) |*val| {
        if (holder.count >= val.*.count) {
            std.mem.swap(NumCount,val,&holder);
        }
    }
}


pub fn part2(allocator: std.mem.Allocator ,io: std.Io, path: []const u8) !u64 {
    var counts: std.ArrayList(NumCount) = .empty;
    defer counts.deinit(allocator);

    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    // Buffer must be at least as large as the longest line + delimiter
    var file_buffer: [256]u8 = undefined;
    var reader = file.reader(io, &file_buffer);


    while (try reader.interface.takeDelimiter('\n')) |raw_line| {
        // Strip '\r' if reading Windows CRLF line endings
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        // std.debug.print("{s}\n", .{ line });
        const num = try std.fmt.parseInt(u64,line,10);

        var isMissing: bool = true;
        for (counts.items) |*count| {
            if (count.num == num) {
               isMissing = false;
              count.count += 1;
             break;
            }
        }

        if (isMissing or counts.items.len == 0) {
            try counts.append(allocator,.{.num = num, .count = 1});
        }


    }

    var biggest: [3]NumCount = undefined;
    for (&biggest) |*big| {
        big.* = .{.num = 0, .count = std.math.maxInt(u64)};
    }

    for (counts.items) |count| {
        compare_low(&biggest,count);
    }

    return biggest[0].num*biggest[1].num*biggest[2].num;
}

fn compare_low(current: *[3]NumCount, new: NumCount) void {
    var holder:NumCount = new;

    for (current) |*val| {
        if (holder.count <= val.*.count) {
            std.mem.swap(NumCount,val,&holder);
        }
    }
}

test "day1-1 Ex" {
    const result = try part1(std.testing.allocator, std.testing.io, "Input/eg/day1.txt");
    try std.testing.expectEqual(@as(u64, 186276), result);
}
//
test "day1-1 real" {
    const result = try part1(std.testing.allocator, std.testing.io, "Input/real/day1.txt");
    try std.testing.expectEqual(@as(u64, 208811148), result);
}
test "day1-2 Ex" {
    const result = try part2(std.testing.allocator, std.testing.io, "Input/eg/day1.txt");
    try std.testing.expectEqual(@as(u64, 193050), result);
}
//
test "day1-2 real" {
    const result = try part2(std.testing.allocator, std.testing.io, "Input/real/day1.txt");
    try std.testing.expectEqual(@as(u64, 36672000), result);
}
