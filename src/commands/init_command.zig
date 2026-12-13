const std = @import("std");

const Context = @import("../Context.zig");
const repo = @import("../repo.zig");

pub fn run(ctx: Context, path: []const u8) !void {
    var arena = std.heap.ArenaAllocator.init(ctx.base_allocator);
    defer arena.deinit();
    const alloc = arena.allocator();

    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(alloc);

    try list.appendSlice(alloc, "toolchain/");
    try list.appendSlice(alloc, path);

    try repo.cpRepoFile(ctx, list.items, "flake.nix");
    const got_script = try repo.tryCpRepoFile(ctx, list.items, "init.fish");

    const fish_cmd = if (!got_script)
        \\git init
        \\git add flake.nix
        \\printf ".direnv/\n" > .gitignore
        \\printf "use flake\n" > .envrc
        \\direnv allow
    else
        \\git init
        \\git add flake.nix
        \\printf ".direnv/\n" > .gitignore
        \\printf "use flake\n" > .envrc
        \\source ./init.fish
        \\rm init.fish
        \\direnv allow 
    ;

    const argv = [_][]const u8{
        "nix",
        "develop",
        ".",
        "--command",
        "fish",
        "-N",
        "-c",
        fish_cmd,
    };

    const result = try std.process.run(alloc, ctx.io, .{
        .argv = &argv,
    });
    defer alloc.free(result.stdout);
    defer alloc.free(result.stderr);

    std.log.info("stdout:\n{s}\nstderr:\n{s}\n", .{ result.stdout, result.stderr });
}
