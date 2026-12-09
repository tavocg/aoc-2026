const std = @import("std");

const file_path = "input.txt";
var file_line_buf: [12]u8 = undefined;

fn rearrange(gpa: std.mem.Allocator, in: []u8) !u64 {
    var len: u64 = in.len;

    for (1..in.len + 1) |chunk_size| {
        const buf = try gpa.alloc(u8, chunk_size);
        defer gpa.free(buf);

        chunk(in, buf) catch continue;

        len = buf.len;
        @memcpy(in[0..buf.len], buf);
        break;
    }

    fill(in, 'r');
    return len;
}

fn chunk(in: []u8, buf: []u8) !void {
    @memset(buf, '?');
    var bufi: u64 = 0;

    for (0..in.len) |i| {
        if (bufi == buf.len) bufi = 0;

        if (in[i] != buf[bufi]) {
            if (in[i] != '?' and buf[bufi] != '?') return error.ChunkFailed;
            if (buf[bufi] == '?') buf[bufi] = in[i];
        }

        bufi += 1;
    }
}

fn fill(in: []u8, char: u8) void {
    for (0..in.len) |i| {
        if (in[i] == '?') {
            in[i] = char;
        }
    }
}

fn first(gpa: std.mem.Allocator, io: std.Io) !u64 {
    const file = try std.Io.Dir.cwd().openFile(io, file_path, .{});
    defer file.close(io);
    var file_reader = file.reader(io, &file_line_buf);
    const reader = &file_reader.interface;

    var total: u64 = 0;
    while (try reader.takeDelimiter('\n')) |line| {
        const len = try rearrange(gpa, line);
        total += len;
    }

    return total;
}

fn second(gpa: std.mem.Allocator, io: std.Io) !u64 {
    const file = try std.Io.Dir.cwd().openFile(io, file_path, .{});
    defer file.close(io);

    const file_stat = try file.stat(io);
    const file_size = file_stat.size;

    const buf = try gpa.alloc(u8, file_size);
    defer gpa.free(buf);

    var file_reader = file.reader(io, buf);
    const reader = &file_reader.interface;

    try reader.readSliceAll(buf);

    var nlcount: u64 = 0;
    for (buf) |c| {
        if (c == '\n') nlcount += 1;
    }

    const proper = try gpa.alloc(u8, buf.len - nlcount);
    defer gpa.free(proper);

    nlcount = 0;
    for (0..buf.len) |i| {
        if (buf[i] != '\n') {
            proper[i - nlcount] = buf[i];
        } else {
            nlcount += 1;
        }
    }

    return try rearrange(gpa, proper);
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    const f = try first(gpa, io);
    const s = try second(gpa, io);

    std.debug.print("{d}\n", .{f});
    std.debug.print("{d}\n", .{s});
}
