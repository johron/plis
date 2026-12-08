const std = @import("std");

const Context = @import("Context.zig");

pub const Config = struct {
    devflakes_repo: []const u8,
    licenses_repo: []const u8,
    languages: []Language,

    pub const Language = struct {
        name: []const u8,
    };
};

pub fn get(ctx: Context) !Config {
    const path = "/home/johron/.config/plis/config.json";
    const file = try std.Io.Dir.openFileAbsolute(ctx.io, path, .{});
    defer file.close(ctx.io);

    const stat = try file.stat(ctx.io);
    const contents = try ctx.base_allocator.alloc(u8, stat.size);
    const bytes_read = try file.readPositionalAll(ctx.io, contents, 0);

    var arena = std.heap.ArenaAllocator.init(ctx.base_allocator);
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

    std.debug.print("{any}\n", .{parsed});

    return parsed;
}
