const std = @import("std");
const ziglint = @import("ziglint");

pub fn build(b: *std.Build) void {
    const run_step = b.step("run", "Run the app");
    const test_step = b.step("test", "Run tests");
    const repro_step = b.step("repro", "Reproduce fuzzer failure");
    const install_step = b.getInstallStep();

    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const filters = b.option(
        []const []const u8,
        "test-filter",
        "Filter tests by substring",
    ) orelse &.{};

    const ziglint_dep = b.dependency("ziglint", .{ .optimize = .ReleaseFast });

    const mod = b.createModule(.{
        .root_source_file = b.path("src/Editor.zig"),
        .target = target,
        .optimize = optimize,
    });

    const options = b.addOptions();
    const fuzz_forever = filters.len == 1 and std.mem.eql(u8, filters[0], "rng fuzz: editor");
    options.addOption(u64, "fuzz_runs", if (fuzz_forever) std.math.maxInt(u64) else 2_000);
    mod.addOptions("build_options", options);

    test_step.dependOn(blk: {
        const run = b.addRunArtifact(b.addTest(.{
            .root_module = mod,
            .filters = filters,
        }));
        break :blk &run.step;
    });

    test_step.dependOn(blk: {
        const paths = b.pathList(&.{ "src", "build.zig" });
        break :blk ziglint.addLint(b, ziglint_dep, paths);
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
    test_step.dependOn(install_step); // make sure main executable gets built as part of tests

    repro_step.dependOn(blk: {
        const run = b.addRunArtifact(b.addExecutable(.{
            .name = "fuzz_repro",
            .root_module = b.createModule(.{
                .root_source_file = b.path("src/repro.zig"),
                .target = target,
                .optimize = optimize,
                .imports = &.{.{ .name = "Editor", .module = mod }},
            }),
        }));
        run.addPassthruArgs();
        break :blk &run.step;
    });
}
