const std = @import("std");

const input_path = "input.txt";
const input_size = 1087;

pub fn main(init: std.process.Init) !void {
    var buf: [input_size + 1]u8 = undefined;
    const path = try load(init.io, &buf);

    var steps = calc(path);
    std.debug.print("{d}\n", .{steps});

    rearrange(path);
    steps = calc(path);
    std.debug.print("{d}\n", .{steps});
}

fn rearrange(p: []u8) void {
    var i: u8 = map('r');
    for (0..p.len) |f| {
        swap(&i, p[f..]);
    }
}

// 1. we need to take i
// 2. find the longest available step
// 3. swap p[i] (in this case, swap will always get the split
//    slice, so we use p[0]) with p[longest] and update i
fn swap(i: *u8, p: []u8) void {
    var want: u8 = i.*;

    // we need to find the next want at most 6 times or until found early
    for (0..6) |_| { // r, o, y, g, b, v
        // for each step, look into the entire slice
        for (p, 0..) |c, f| {
            // found the longest one, swap and update i
            if (map(c) == want) {
                std.mem.swap(u8, &p[0], &p[f]);
                i.* = want;
                return;
            }
        }

        want = prev(want);
    }
}

fn prev(i: u8) u8 {
    if (i == 0) {
        return 5;
    }
    return i - 1;
}

fn walk(i: u8, f: u8) u64 {
    return 6 - (i + 6 - f) % 6;
}

fn map(value: u8) u8 {
    return switch (value) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => 0,
    };
}

fn unmap(value: u8) u8 {
    return switch (value) {
        0 => 'r',
        1 => 'o',
        2 => 'y',
        3 => 'g',
        4 => 'b',
        5 => 'v',
        else => 0,
    };
}

fn calc(p: []const u8) u64 {
    var steps: u64 = 0;
    var i: u8 = map('r');

    for (p) |c| {
        const f = map(c);
        steps += walk(i, f);
        i = f;
    }

    return steps;
}

fn load(io: std.Io, buf: []u8) ![]u8 {
    var f = try std.Io.Dir.cwd().openFile(io, input_path, .{});
    defer f.close(io);

    var fr = f.reader(io, buf);
    const r = &fr.interface;

    return try r.takeDelimiter('\n') orelse "";
}

test "calc steps" {
    var buf: [input_size + 1]u8 = undefined;
    const path = try load(std.testing.io, &buf);
    try std.testing.expectEqual(
        @as(u64, 3958),
        calc(path),
    );
}
