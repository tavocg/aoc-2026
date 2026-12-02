const std = @import("std");

const Id = [3]u8;
const Count = u16;

pub fn main(init: std.process.Init) !void {
    var f = try std.Io.Dir.cwd().openFile(init.io, "input.txt", .{});
    defer f.close(init.io);

    var buf: [4]u8 = undefined;
    var fr = f.reader(init.io, &buf);
    const r = &fr.interface;

    var m: std.array_hash_map.Auto(Id, Count) = .empty;
    defer m.deinit(init.gpa);

    while (try r.takeDelimiter('\n')) |line| {
        const id = line[0..3].*;
        var count: u16 = 1;

        if (m.get(id)) |v| {
            count = v + 1;
        }

        try m.put(init.gpa, id, count);
    }

    m.sort(SortContext{ .values = m.values() });
    const keys = m.keys();
    const len = m.count();

    const m1 = try std.fmt.parseInt(u64, &keys[0], 10);
    const m2 = try std.fmt.parseInt(u64, &keys[1], 10);
    const m3 = try std.fmt.parseInt(u64, &keys[2], 10);

    const l1 = try std.fmt.parseInt(u64, &keys[len - 3], 10);
    const l2 = try std.fmt.parseInt(u64, &keys[len - 2], 10);
    const l3 = try std.fmt.parseInt(u64, &keys[len - 1], 10);

    std.debug.print("most: {d}\n", .{m1 * m2 * m3});
    std.debug.print("least: {d}\n", .{l1 * l2 * l3});
}

const SortContext = struct {
    values: []const Count,

    pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
        return ctx.values[a] > ctx.values[b];
    }
};
