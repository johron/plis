const std = @import("std");
const git = @import("git2");

const Context = @import("../Context.zig");
const util = @import("../util.zig");

pub fn run(ctx: Context) !void {
    const repo = ctx.config.repo;
    if (repo.len == 0) {
        return error.InvalidGitRepo;
    }

    var path_buf: [std.fs.max_path_bytes]u8 = undefined;
    const config_dir = try util.getConfigDir(ctx.env, &path_buf);

    const suffix = try std.fmt.bufPrint(path_buf[config_dir.len..], "/repo", .{});
    const dest_path = path_buf[0 .. config_dir.len + suffix.len];

    var arena = std.heap.ArenaAllocator.init(ctx.base_allocator);
    defer arena.deinit();

    try downloadRepo(arena.allocator(), ctx.io, repo, dest_path);
}

pub fn downloadRepo(
    allocator: std.mem.Allocator,
    io: std.Io,
    repo: []const u8,
    dest_path: []const u8,
) !void {
    const url = try std.fmt.allocPrint(
        allocator,
        "https://api.github.com/repos/{s}/tarball",
        .{repo},
    );
    defer allocator.free(url);

    std.debug.print("Fetching: '{s}'\n", .{url});

    var client = std.http.Client{
        .allocator = allocator,
        .io = io,
    };
    defer client.deinit();

    const uri = try std.Uri.parse(url);

    var req = try client.request(.GET, uri, .{
        .extra_headers = &.{
            .{ .name = "User-Agent", .value = "pretty-little-init-script" },
            .{ .name = "Accept", .value = "application/vnd.github+json" },
        },
    });
    defer req.deinit();

    try req.sendBodiless();
    var redirect_buf: [8 * 1024]u8 = undefined;
    var response = try req.receiveHead(&redirect_buf);

    if (response.head.status != .ok) {
        std.log.err("{s}\n", .{@tagName(response.head.status)});
        return error.DownloadFailed;
    }

    var transfer_buf: [16 * 1024]u8 = undefined;
    const body_reader = response.reader(&transfer_buf);

    var flate_buf: [std.compress.flate.max_window_len]u8 = undefined;
    var decomp = std.compress.flate.Decompress.init(body_reader, .gzip, &flate_buf);

    try std.Io.Dir.cwd().deleteTree(io, dest_path);
    try std.Io.Dir.cwd().createDirPath(io, dest_path);

    var out_dir = try std.Io.Dir.cwd().openDir(io, dest_path, .{});
    defer out_dir.close(io);

    try std.tar.pipeToFileSystem(io, out_dir, &decomp.reader, .{
        .strip_components = 1,
    });
}
