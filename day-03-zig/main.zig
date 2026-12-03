const std = @import("std");

const file_size: u64 = 20022;
const file_name: []const u8 = "input.txt";

pub fn main(init: std.process.Init) !void {
    var buf: [file_size]u8 = undefined;
    try load(init.io, &buf);
    for (buf) |c| {
        std.debug.print("{c}", .{c});
    }
}

fn load(io: std.Io, buf: []u8) !void {
    const f = try std.Io.Dir.cwd().openFile(io, file_name, .{});
    defer f.close(io);
    var fr = f.reader(io, &.{});
    const r = &fr.interface;
    try r.readSliceAll(buf);
}
