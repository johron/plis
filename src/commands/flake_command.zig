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

    const fish_cmd =
        \\if test -s .gitignore
        \\    printf "\n.direnv/\n" >> .gitignore
        \\else
        \\    printf ".direnv/\n" > .gitignore
        \\end
        \\if test -s .envrc
        \\    printf "\nuse flake\n" >> .envrc
        \\else
        \\    printf "use flake\n" > .envrc
        \\end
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
