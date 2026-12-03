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

    // Part 1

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
    std.debug.print("Distance traveled (part 1): {d}\n", .{distance});

    // Part 2

    var pos: usize = 0;
    distance = 0;

    var freqs = std.AutoHashMap(u8, u64).init(arena);
    defer freqs.deinit();

    for (line) |ch| {
        const entry = try freqs.getOrPut(ch);
        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    for (line) |_| {
        var wp: u8 = roygbv.len;
        while (wp > 0) {
            const next: usize = (pos + wp) % roygbv.len;
            if (freqs.get(roygbv[next])) |count| {
                if (count > 0) {
                    distance += wp;
                    if (freqs.getPtr(roygbv[next])) |value_ptr| {
                        value_ptr.* -= 1;
                    }
                    pos = next;
                    break;
                }
            }

            wp -= 1;
        }
    }

    std.debug.print("Distance traveled (part 2): {d}\n", .{distance});
}
