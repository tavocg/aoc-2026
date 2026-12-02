const std = @import("std");

const Id = [3]u8;
const Count = u16;
const Map = std.array_hash_map.Auto(Id, Count);

pub fn main(init: std.process.Init) !void {
    var m = try build(init.io, init.gpa);
    defer m.deinit(init.gpa);

    std.debug.print("most: {d}\n", .{try most(m)});
    std.debug.print("least: {d}\n", .{try least(m)});
}

fn build(io: std.Io, gpa: std.mem.Allocator) !Map {
    var f = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer f.close(io);

    var buf: [4]u8 = undefined;
    var fr = f.reader(io, &buf);
    const r = &fr.interface;

    var m: Map = .empty;
    errdefer m.deinit(gpa);

    while (try r.takeDelimiter('\n')) |line| {
        const id = line[0..3].*;
        var count: Count = 1;

        if (m.get(id)) |v| {
            count = v + 1;
        }

        try m.put(gpa, id, count);
    }

    m.sort(SortContext{ .values = m.values() });

    return m;
}

fn most(m: Map) !u64 {
    const keys = m.keys();

    const m1 = try std.fmt.parseInt(u64, &keys[0], 10);
    const m2 = try std.fmt.parseInt(u64, &keys[1], 10);
    const m3 = try std.fmt.parseInt(u64, &keys[2], 10);

    return m1 * m2 * m3;
}

fn least(m: Map) !u64 {
    const keys = m.keys();
    const len = m.count();

    const l1 = try std.fmt.parseInt(u64, &keys[len - 3], 10);
    const l2 = try std.fmt.parseInt(u64, &keys[len - 2], 10);
    const l3 = try std.fmt.parseInt(u64, &keys[len - 1], 10);

    return l1 * l2 * l3;
}

const SortContext = struct {
    values: []const Count,

    pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
        return ctx.values[a] > ctx.values[b];
    }
};

test "correct most common multiplication" {
    const gpa = std.testing.allocator;
    var m = try build(std.testing.io, gpa);
    defer m.deinit(gpa);

    try std.testing.expectEqual(
        @as(u64, 236505828),
        try most(m),
    );
}

test "correct least common multiplication" {
    const gpa = std.testing.allocator;
    var m = try build(std.testing.io, gpa);
    defer m.deinit(gpa);

    try std.testing.expectEqual(
        @as(u64, 275757876),
        try least(m),
    );
}
