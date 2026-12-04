const std = @import("std");

const day1a = @import("day1a.zig");
const day1b = @import("day1b.zig");
const day2a = @import("day2a.zig");
const day2b = @import("day2b.zig");
const day3a = @import("day3a.zig");
const day3b = @import("day3b.zig");
const day4a = @import("day4a.zig");
const day4b = @import("day4b.zig");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const user_args = args[1..];

    const day = if (user_args.len > 0)
        try std.fmt.parseInt(u8, user_args[0], 10)
    else
        1;
    if (day < 1 or day > 25) return error.InvalidDay;

    const part: u8 = if (user_args.len > 1)
        if (user_args[1].len == 1 and (user_args[1][0] == 'a' or user_args[1][0] == 'b'))
            user_args[1][0]
        else
            return error.InvalidDay
    else
        'b';

    const input_path = if (user_args.len > 2)
        user_args[2]
    else
        try std.fmt.allocPrint(arena, "Input/day{d}.txt", .{day});

    var my_arena: std.heap.ArenaAllocator = .init(init.gpa);
    defer my_arena.deinit();

    const allocator = my_arena.allocator();

    const input = try std.Io.Dir.cwd().readFileAlloc(
        init.io,
        input_path,
        arena,
        .unlimited, // Or pass a max byte limit like .limited(1024 * 1024)
    );
    defer arena.free(input);

    const warmup = try allocator.alloc(u8, 64 * 1024); //64k warmup to avoid slowdowns in timings (not cheating i promise fr fr)
    allocator.free(warmup);

    const daynum: usize = (day - 1) * 2 + (part - 'a');



    const start = std.Io.Clock.Timestamp.now(init.io, .awake);

    const answer = switch (daynum) {
        0 => try day1a.solve(allocator, input),
        1 => try day1b.solve(allocator, input),
        2 => day2a.solve(input),
        3 => day2b.solve(input),
        4 => try day3a.solve(allocator, input),
        5 => try day3b.solve(allocator, input),
        6 => try day4a.solve(allocator, input),
        7 => try day4b.solve(allocator, input),
        else => return error.DayNotImplemented,
    };

    const end = std.Io.Clock.Timestamp.now(init.io, .awake);
    const elapsed = start.durationTo(end);

    var stdout_buffer: [128]u8 = undefined;
    var stdout_file_writer: std.Io.File.Writer = .init(.stdout(), init.io, &stdout_buffer);
    const stdout_writer = &stdout_file_writer.interface;

    try stdout_writer.print("Elapsed: {d} ns ({d:.3} ms)\n", .{
        elapsed.raw.nanoseconds,
        @as(f64, @floatFromInt(elapsed.raw.nanoseconds)) / @as(f64, @floatFromInt(std.time.ns_per_ms)),
    });

    try stdout_writer.print("Day {d}: {d}\n", .{ day, answer });
    try stdout_writer.flush();
}
