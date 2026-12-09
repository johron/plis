const std = @import("std");

const Context = @import("Context.zig");

pub fn getConfigDir(env: *const std.process.Environ.Map, buf: *[std.fs.max_path_bytes]u8) ![]const u8 {
    if (env.get("XDG_CONFIG_HOME")) |xdg| {
        if (xdg.len > 0) return xdg;
    }

    const home = env.get("HOME") orelse return error.HomeDirUnavailable;
    return std.fmt.bufPrint(buf, "{s}/.config/plis", .{home});
}

pub fn dirExists(io: std.Io, path: []const u8) !bool {
    var dir = std.Io.Dir.cwd().openDir(io, path, .{}) catch |err| switch (err) {
        error.FileNotFound, error.NotDir => return false,
        else => return err,
    };

    dir.close(io);
    return true;
}
