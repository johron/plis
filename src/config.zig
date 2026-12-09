const std = @import("std");

const Context = @import("Context.zig");

pub const Config = struct {
    repo: []const u8,
};

pub fn get(io: std.Io, base_allocator: std.mem.Allocator) !Config {
    const path = "/home/johron/.config/plis/config.json";
    const file = try std.Io.Dir.openFileAbsolute(io, path, .{});
    defer file.close(io);

    const stat = try file.stat(io);
    const contents = try base_allocator.alloc(u8, stat.size);
    const bytes_read = try file.readPositionalAll(io, contents, 0);

    var arena = std.heap.ArenaAllocator.init(base_allocator);
    defer arena.deinit();

    var scanner = std.json.Scanner.initCompleteInput(arena.allocator(), contents[0..bytes_read]);
    defer scanner.deinit();

    var diagnostics = std.json.Diagnostics{};
    scanner.enableDiagnostics(&diagnostics);

    const parsed = std.json.parseFromTokenSourceLeaky(Config, arena.allocator(), &scanner, .{}) catch |err| {
        std.log.err("Failed to parse {s} at line {d}, col {d}: {s}", .{
            path,
            diagnostics.getLine(),
            diagnostics.getColumn(),
            @errorName(err),
        });
        return error.InvalidConfig;
    };

    // std.debug.print("{any}\n", .{parsed});

    return parsed;
}
