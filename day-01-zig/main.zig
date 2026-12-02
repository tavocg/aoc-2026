const std = @import("std");

const Id = [3]u8;
const Count = u16;

const Candidate = struct {
    id: Id,
    count: Count,
};

var top = [3]Candidate{
    .{ .id = .{ 0, 0, 0 }, .count = 0 },
    .{ .id = .{ 0, 0, 0 }, .count = 0 },
    .{ .id = .{ 0, 0, 0 }, .count = 0 },
};

pub fn main(init: std.process.Init) !void {
    var f = try std.Io.Dir.cwd().openFile(init.io, "input.txt", .{});
    defer f.close(init.io);

    var buf: [4]u8 = undefined;
    var fr = f.reader(init.io, &buf);
    const r = &fr.interface;

    var m = std.AutoHashMap(Id, Count).init(init.gpa);
    defer m.deinit();

    while (try r.takeDelimiter('\n')) |line| {
        const id = line[0..3].*;
        var c = Candidate{ .id = id, .count = 0 };

        if (m.get(id)) |count| {
            c.count = count + 1;
        } else {
            c.count = 1;
        }

        try m.put(c.id, c.count);
        scan(c);
    }

    const a = try std.fmt.parseInt(u64, &top[0].id, 10);
    const b = try std.fmt.parseInt(u64, &top[1].id, 10);
    const c = try std.fmt.parseInt(u64, &top[2].id, 10);

    std.debug.print("{d}\n", .{a * b * c});
}

fn scan(c: Candidate) void {
    if (top[0].count < c.count) {
        if (!std.mem.eql(u8, &top[0].id, &c.id)) {
            if (!std.mem.eql(u8, &top[1].id, &c.id)) {
                top[2] = top[1];
            }
            top[1] = top[0];
        }
        top[0] = c;
        return;
    }

    if (top[1].count < c.count) {
        if (!std.mem.eql(u8, &top[1].id, &c.id)) {
            top[2] = top[1];
        }
        top[1] = c;
        return;
    }

    if (top[2].count < c.count) {
        top[2] = c;
        return;
    }
}
