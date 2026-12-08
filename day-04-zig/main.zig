const std = @import("std");

// rgbrgbrgbr => rgb
// ?rv        => xrv
// o??v???y   => oxyvx
// ??bg?v??   => xvbg
// ??b?????   => b
// ???        => x

const file_path = "input.test.txt";
var buf: [12]u8 = undefined;

fn main(init: std.process.Init) !void {
    const io = init.io;
    const file = try std.Io.Dir.cwd().openFile(io, file_path, .{});
    defer file.close(io);

    var file_reader = file.reader(io, &buf);
    const reader = &file_reader.interface;

    while (try reader.takeDelimiter('\n')) |line| {
        reprint(line);
    }
}

fn reprint(in: []u8) void {
    std.debug.print("{s} -> rearranged\n", .{in});
}
