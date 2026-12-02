const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const roygbv = [6]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
    const io = init.io;
    const arena = init.arena.allocator();

    var args = try init.minimal.args.iterateAllocator(arena);

    _ = args.skip();

    const filename = args.next() orelse {
        std.log.warn("A filename argument is required.", .{});
        std.process.exit(1);
    };

    std.debug.print("Opening file: {s}\n", .{filename});

    const file_contents = try std.Io.Dir.cwd().readFileAlloc(
        io,
        filename,
        arena,
        .limited(4096),
    );

    const line = std.mem.trimEnd(u8, file_contents, "\r\n");

    std.debug.print("Line: {s}\n", .{line});

    var distance: usize = 0;
    var idx: usize = 1;
    for (line) |ch| {
        while (roygbv[idx] != ch) {
            distance += 1;
            idx = (idx + 1) % 6;
        }
        idx = (idx + 1) % 6;
        distance += 1;
    }
    std.debug.print("Distance traveled: {d}\n", .{distance});
}
