const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;

    var args = try init.minimal.args.iterateAllocator(allocator);
    _ = args.skip();

    const filename = args.next() orelse {
        std.log.warn("A filename argument is required.", .{});
        std.process.exit(1);
    };
    const file = try std.Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);

    var buf: [4096]u8 = undefined;
    var reader = file.reader(io, &buf);

    var matrix: std.ArrayList([]u8) = .empty;
    defer {
        for (matrix.items) |row| allocator.free(row);
        matrix.deinit(allocator);
    }

    while (try reader.interface.takeDelimiter('\n')) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        const row = try allocator.dupe(u8, line);
        try matrix.append(allocator, row);
    }

    const grid: [][]u8 = matrix.items;

    for (grid) |row| {
        for (row) |col| {
            std.debug.print("{c}", .{col});
        }
        std.debug.print("\n", .{});
    }
}
