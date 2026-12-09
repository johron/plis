const Context = @import("Context.zig");

pub fn ensure_repo(ctx: Context) !void {
    _ = ctx; // autofix
    return error.TODO;
}

pub fn get_flake(ctx: Context, lang: []const u8, specimen: []const u8) ![]const u8 {
    _ = lang; // autofix
    _ = specimen; // autofix
    _ = ctx; // autofix
}

pub fn get_gitignore(ctx: Context, lang: []const u8, specimen: []const u8) ![]const u8 {
    _ = lang; // autofix
    _ = specimen; // autofix
    _ = ctx; // autofix
}

pub fn cp_template_files(ctx: Context, path: []const u8, lang: []const u8, specimen: []const u8) !void {
    _ = ctx; // autofix
    _ = path; // autofix
    _ = lang; // autofix
    _ = specimen; // autofix
}

pub fn get_license(ctx: Context) ![]const u8 {
    _ = ctx; // autofix
}
