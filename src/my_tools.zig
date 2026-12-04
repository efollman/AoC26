const std = @import("std");
///just an easier file reader, caller owns the memory
pub fn line_reader(allocator: std.mem.Allocator, io: std.Io, comptime buffersize: usize, localpath: []const u8) ![][]u8 {
    var lineList: std.ArrayList([]u8) = .empty;
    errdefer {
        for (lineList.items) |slice| {
            allocator.free(slice);
        }
        lineList.deinit(allocator);
    }

    const file = try std.Io.Dir.cwd().openFile(io, localpath, .{});
    defer file.close(io);

    // Buffer must be at least as large as the longest line + delimiter
    var file_buffer: [buffersize]u8 = undefined;
    var reader = file.reader(io, &file_buffer);

    while (try reader.interface.takeDelimiter('\n')) |raw_line| {
        // Strip '\r' if reading Windows CRLF line endings
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        // std.debug.print("{s}\n", .{ line });

        try lineList.append(allocator, try allocator.dupe(u8, line));
    }

    return try lineList.toOwnedSlice(allocator);
}

pub fn line_splitter(allocator: std.mem.Allocator, text_block: []const u8) ![][]u8 {
    var lineList: std.ArrayList([]u8) = .empty;
    errdefer {
        for (lineList.items) |slice| {
            allocator.free(slice);
        }
        lineList.deinit(allocator);
    }

    var lines = std.mem.splitScalar(u8, text_block, '\n');

    while (lines.next()) |line| {
        try lineList.append(allocator, try allocator.dupe(u8, line));
    }

    return try lineList.toOwnedSlice(allocator);
}

test "reader test" {
    const allocator = std.testing.allocator;
    const lol = try line_reader(allocator, std.testing.io, 64, "test/reader_eg.txt");
    defer {
        for (lol) |l| {
            allocator.free(l);
        }
        allocator.free(lol);
    }

    const expected = [_][]const u8{
        "57",
        "57",
        "55",
        "57",
        "76",
        "78",
        "57",
        "45",
        "43",
        "78",
        "43",
        "76",
        "43",
        "78",
        "57",
        "45",
        "57",
        "76",
        "43",
        "43",
        "76",
    };

    try std.testing.expectEqual(expected.len, lol.len);

    for (lol, expected) |l, e| {
        try std.testing.expectEqualStrings(e, l);
    }
}

test "splitter test" {
    const allocator = std.testing.allocator;

    const input =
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
    ;

    const lol = try line_splitter(allocator, input);

    defer {
        for (lol) |l| {
            allocator.free(l);
        }
        allocator.free(lol);
    }

    const expected = [_][]const u8{
        "57",
        "57",
        "55",
        "57",
        "76",
        "78",
        "57",
        "45",
        "43",
        "78",
        "43",
        "76",
        "43",
        "78",
        "57",
        "45",
        "57",
        "76",
        "43",
        "43",
        "76",
    };

    try std.testing.expectEqual(expected.len, lol.len);

    for (lol, expected) |l, e| {
        try std.testing.expectEqualStrings(e, l);
    }
}
