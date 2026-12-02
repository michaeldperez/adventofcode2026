const std = @import("std");

const Entry = struct { num: u64, freq: u64 };

fn compareEntries(_: void, a: Entry, b: Entry) std.math.Order {
    return std.math.order(a.freq, b.freq);
}

pub fn main(init: std.process.Init) !void {
    var args = try init.minimal.args.iterateAllocator(init.gpa);
    defer args.deinit();

    _ = args.skip();

    const filename = args.next() orelse {
        std.log.warn("A filename argument is required.", .{});
        std.process.exit(1);
    };

    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var freqs = std.AutoHashMap(u64, u64).init(allocator);
    var dequeue: std.PriorityDequeue(Entry, void, compareEntries) = .empty;
    defer freqs.deinit();
    defer dequeue.deinit(allocator);

    const io = init.io;
    const file = try std.Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);

    var buf: [4096]u8 = undefined;
    var reader = file.reader(io, &buf);

    while (try reader.interface.takeDelimiter('\n')) |raw_line| {
        const line = std.mem.trimEnd(u8, raw_line, "\r");
        const num = try std.fmt.parseUnsigned(u64, line, 10);

        const entry = try freqs.getOrPut(num);

        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }

        entry.value_ptr.* += 1;
    }

    var it = freqs.iterator();
    while (it.next()) |kv| {
        try dequeue.push(allocator, .{
            .num = kv.key_ptr.*,
            .freq = kv.value_ptr.*,
        });
    }

    var max_product: usize = 1;
    var min_product: usize = 1;

    for (0..3) |_| {
        if (dequeue.popMax()) |max_entry| {
            max_product *= max_entry.num;
        }
    }
    std.debug.print("Product of 3 most common: {d}\n", .{max_product});

    for (0..3) |_| {
        if (dequeue.popMin()) |min_entry| {
            min_product *= min_entry.num;
        }
    }

    std.debug.print("Product of 3 least common: {d}\n", .{min_product});
}
