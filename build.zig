const std = @import("std");

pub fn build(b: *std.Build) !void {
    const run_step = b.step("run", "Run the app");
    const test_step = b.step("test", "Run tests");
    const repro_step = b.step("repro", "Reproduce fuzzer failure");
    const lint_step = b.step("lint", "Lint sources");
    const install_step = b.getInstallStep();

    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const filters = b.option(
        []const []const u8,
        "test-filter",
        "Filter tests by substring",
    ) orelse &.{};

    const mod = b.createModule(.{
        .root_source_file = b.path("src/Editor.zig"),
        .target = target,
        .optimize = optimize,
    });

    const options = b.addOptions();
    const fuzz_forever = filters.len == 1 and std.mem.startsWith(u8, filters[0], "rng fuzz:");
    options.addOption(u64, "fuzz_runs", if (fuzz_forever) std.math.maxInt(u64) else 2_000);
    mod.addOptions("build_options", options);

    test_step.dependOn(blk: {
        const run = b.addRunArtifact(b.addTest(.{ .root_module = mod, .filters = filters }));
        break :blk &run.step;
    });

    lint_step.dependOn(blk: {
        const host = b.graph.host.result;
        const name = if (host.os.tag == .linux) "ziglint_linux_amd64" else "ziglint_macos_arm64";
        const ziglint = try b.dependencyLazy(name, .{});
        const run = std.Build.Step.Run.create(b, "ziglint");
        run.addFileArg(ziglint.path("ziglint"));
        run.setCwd(b.path("."));
        run.has_side_effects = true;
        break :blk &run.step;
    });

    run_step.dependOn(blk: {
        const main = b.addExecutable(.{
            .name = "edit",
            .root_module = b.createModule(.{
                .root_source_file = b.path("src/main.zig"),
                .target = target,
                .optimize = optimize,
                .imports = &.{.{ .name = "Editor", .module = mod }},
            }),
        });
        b.installArtifact(main);
        const run = b.addRunArtifact(main);
        run.step.dependOn(install_step); // run from prefix
        run.addPassthruArgs(); // pass args: e.g. zig build run -- arg1
        break :blk &run.step;
    });
    // Make sure main executable gets built as part of tests. Let's only do this in debug mode so it
    // doesn't slow down launching the fuzzer.
    if (optimize == .debug) test_step.dependOn(install_step);

    repro_step.dependOn(blk: {
        const repro = b.addExecutable(.{
            .name = "fuzz_repro",
            .root_module = b.createModule(.{
                .root_source_file = b.path("src/repro.zig"),
                .target = target,
                .optimize = optimize,
                .imports = &.{.{ .name = "Editor", .module = mod }},
            }),
        });
        if (optimize == .debug) test_step.dependOn(&repro.step);
        const run = b.addRunArtifact(repro);
        run.addPassthruArgs();
        break :blk &run.step;
    });
}
