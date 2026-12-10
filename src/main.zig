const std = @import("std");

const git = @import("git2");

const commands = @import("commands/commands.zig");
const config_system = @import("config.zig");
const Context = @import("Context.zig");

pub fn main(init: std.process.Init) !void {
    const base_allocator = init.arena.allocator();

    var ctx = Context{
        .io = init.io,
        .env = init.environ_map,
        .base_allocator = base_allocator,
        .config = undefined,
    };

    ctx.config = try config_system.get(ctx);

    const init_res = git.git_libgit2_init();
    if (init_res < 0) return error.Libgit2InitFailed;
    defer _ = git.git_libgit2_shutdown();

    const args = try init.minimal.args.toSlice(init.arena.allocator());
    try commands.parse(ctx, args);
}
