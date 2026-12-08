const std = @import("std");

const file_path = "input.txt";

const MapError = error{
    OutOfRange,
    InvalidSquareWidth,
};

const Map = struct {
    bytes: []u8,

    fn width(self: *const Map) u64 {
        var w: u64 = 0;
        for (self.bytes) |c| {
            if (c == '\n') break;
            w += 1;
        }
        return w;
    }

    fn height(self: *const Map) u64 {
        var nl_count: u64 = 0;
        for (self.bytes) |c| {
            if (c == '\n') nl_count += 1;
        }
        return nl_count;
    }

    fn get(self: *const Map, x: u64, y: u64) !u8 {
        const w = self.width();
        const h = self.height();
        if (x >= w) return MapError.OutOfRange;
        if (y >= h) return MapError.OutOfRange;
        const idx = (y * (w + 1)) + x;
        return self.bytes[idx];
    }

    fn is_tree(self: *const Map, x: u64, y: u64) !bool {
        const v = self.get(x, y) catch |err| {
            return err;
        };
        return v == '#';
    }

    fn is_square(self: *const Map, x: u64, y: u64, w: u64, rot: u64) !bool {
        if (w <= 1) return MapError.InvalidSquareWidth;
        const tw = w - 1;

        const nums: []const []const u64 = &.{
            &.{ x + rot, y },
            &.{ x + tw, y + rot },
            &.{ x, y + tw - rot },
            &.{ x + tw - rot, y + tw },
        };

        for (nums) |num| {
            const ok = self.is_tree(num[0], num[1]) catch |err| {
                return err;
            };
            if (!ok) return ok;
        }

        return true;
    }
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const file = try std.Io.Dir.cwd().openFile(io, file_path, .{});
    defer file.close(io);

    const stat = try file.stat(io);
    const file_size = stat.size;

    const gpa = init.gpa;

    const buf = try gpa.alloc(u8, file_size);
    defer gpa.free(buf);

    var file_reader = file.reader(io, buf);
    const reader = &file_reader.interface;
    try reader.readSliceAll(buf);

    const map = Map{ .bytes = buf };

    var square_count: u64 = 0;
    const checks = map.height() - 1;

    std.debug.print("\rlines checked: {d}/{d} | square count: {d}", .{ 0, checks + 1, square_count });

    for (0..checks) |y| {
        for (0..map.width() - 1) |x| {
            const min_width = @max(map.width() - x, map.height() - y);
            for (2..min_width + 1) |w| {
                for (0..w - 1) |rot| {
                    const is_square = map.is_square(x, y, w, rot) catch false;
                    if (is_square) square_count += 1;
                }
            }
        }
        const checked = (y + 1);
        // checks + 1 because the last line is "already checked", there can be no square there.
        std.debug.print("\rlines checked: {d}/{d} | square count: {d}", .{ checked, checks + 1, square_count });
    }

    std.debug.print("\n{d}\n", .{square_count});
}
