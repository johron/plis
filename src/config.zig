const std = @import("std");

const Context = @import("Context.zig");
const util = @import("util.zig");

pub const Config = struct {
    repo: []const u8,
};

pub fn get(ctx: Context) !Config {
    try ensureDirectory(ctx);
    try ensureConfigFile(ctx);

    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const config_dir = try util.getConfigDir(ctx.env, &path_buf);

    const suffix = try std.fmt.bufPrint(path_buf[config_dir.len..], "/config.json", .{});
    const path = path_buf[0 .. config_dir.len + suffix.len];

    const file = try std.Io.Dir.openFileAbsolute(ctx.io, path, .{});
    defer file.close(ctx.io);

    const stat = try file.stat(ctx.io);
    const contents = try ctx.base_allocator.alloc(u8, stat.size);
    defer ctx.base_allocator.free(contents);
    const bytes_read = try file.readPositionalAll(ctx.io, contents, 0);

    var arena = std.heap.ArenaAllocator.init(ctx.base_allocator);
    defer arena.deinit();

    var scanner = std.json.Scanner.initCompleteInput(arena.allocator(), contents[0..bytes_read]);
    defer scanner.deinit();

    var diagnostics = std.json.Diagnostics{};
    scanner.enableDiagnostics(&diagnostics);

    const parsed = std.json.parseFromTokenSourceLeaky(Config, arena.allocator(), &scanner, .{}) catch |err| {
        std.log.err("failed to parse {s} at line {d}, col {d}: {s}", .{
            path,
            diagnostics.getLine(),
            diagnostics.getColumn(),
            @errorName(err),
        });
        return error.InvalidConfig;
    };

    return .{
        .repo = try ctx.base_allocator.dupe(u8, parsed.repo),
    };
}

fn ensureConfigFile(ctx: Context) !void {
    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const config_dir = try util.getConfigDir(ctx.env, &path_buf);

    const suffix = try std.fmt.bufPrint(path_buf[config_dir.len..], "/config.json", .{});
    const path = path_buf[0 .. config_dir.len + suffix.len];

    var exists: bool = true;
    std.Io.Dir.accessAbsolute(
        ctx.io,
        path,
        .{},
    ) catch |err| switch (err) {
        error.FileNotFound => exists = false,
        else => return err,
    };

    if (exists) {
        return;
    }

    var arena = std.heap.ArenaAllocator.init(ctx.base_allocator);
    defer arena.deinit();

    const config = Config{
        .repo = "johron/plis-repo", // use my plis repo as default
    };

    const json_str = try std.json.Stringify.valueAlloc(arena.allocator(), config, .{
        .whitespace = .indent_2,
    });

    const file = try std.Io.Dir.cwd().createFile(ctx.io, path, .{});
    defer file.close(ctx.io);

    var buffer: [1024]u8 = undefined;
    var file_writer = file.writer(ctx.io, &buffer);
    const writer = &file_writer.interface;

    try writer.writeAll(json_str);

    try writer.flush();
}

pub fn ensureDirectory(ctx: Context) !void {
    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const config_dir = try util.getConfigDir(ctx.env, &path_buf);

    if (try util.dirExists(ctx.io, config_dir)) {
        return;
    }

    try std.Io.Dir.cwd().createDirPath(ctx.io, config_dir);

    return;
}
