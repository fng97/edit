const std = @import("std");

const Editor = @import("Editor");
const EditorFuzzCtx = Editor.EditorFuzzCtx;
const fuzzEditor = Editor.fuzzEditor;
const fuzzEditorRng = Editor.fuzzEditorRng;

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const io = init.io;

    var ctx: EditorFuzzCtx = .{ .buffers = try .alloc(
        allocator,
        .{ .file_size_max = EditorFuzzCtx.file_size_max },
    ) };
    var args_iterator = init.minimal.args.iterate();
    std.debug.assert(args_iterator.skip());
    const arg = args_iterator.next() orelse {
        const crash = try std.Io.Dir.cwd().readFileAlloc(
            io,
            ".zig-cache/f/crash",
            allocator,
            .unlimited,
        );
        defer allocator.free(crash);

        var smith: std.testing.Smith = .{ .in = crash };
        return fuzzEditor(&ctx, &smith);
    };

    if (std.mem.startsWith(u8, arg, "--seed=")) {
        const seed = try std.fmt.parseUnsigned(u64, arg["--seed=".len..], 0);
        var prng: std.Random.DefaultPrng = .init(seed);
        while (true) {
            const run_seed = prng.random().int(u64);
            std.debug.print("0x{x}\n", .{run_seed});
            try fuzzEditorRng(&ctx, run_seed);
        }
    } else if (std.mem.startsWith(u8, arg, "--run=")) {
        try fuzzEditorRng(&ctx, try std.fmt.parseUnsigned(u64, arg["--run=".len..], 0));
    } else {
        std.debug.print("usage: zig build repro [-- --seed=<test seed> | --run=<run seed>]\n", .{});
        return error.InvalidArgument;
    }
}
