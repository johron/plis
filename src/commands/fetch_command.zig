const Context = @import("../Context.zig");
const repo = @import("../repo.zig");

pub fn run(ctx: Context) !void {
    try repo.fetchRepo(ctx);
}
