const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const selected_day = b.option(u8, "day", "Default Advent of Code day (1-25)");

    if (selected_day) |day| {
        if (day < 1 or day > 25) {
            @panic("day must be between 1 and 25");
        }
    }

    const options = b.addOptions();
    options.addOption(u8, "day", selected_day orelse 1);

    const exe_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    exe_module.addImport("build_options", options.createModule());

    const exe = b.addExecutable(.{
        .name = "AoC26",
        .root_module = exe_module,
    });
    b.installArtifact(exe);

    const run_step = b.step("run", "Run an Advent of Code day");
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.addPassthruArgs();
    run_step.dependOn(&run_cmd.step);

    const test_step = b.step("test", "Run Advent of Code tests");
    const tests_module = b.createModule(.{
        .root_source_file = if (selected_day) |day|
            b.path(b.fmt("src/day{d}.zig", .{day}))
        else
            b.path("src/all_tests.zig"),
        .target = target,
        .optimize = optimize,
    });
    const tests = b.addTest(.{ .root_module = tests_module });
    const run_tests = b.addRunArtifact(tests);
    run_tests.has_side_effects = true; //remove this to have tests only run when changes happen
    test_step.dependOn(&run_tests.step);
}
