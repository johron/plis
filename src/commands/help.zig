const std = @import("std");
const build_options = @import("build_options");

pub fn printVersion() void {
    std.debug.print("plis {s}\n", .{build_options.version});
}

pub fn printUsage() void {
    std.debug.print("Usage: plis [OPTIONS] <command>\n", .{});
}

pub fn printHelp() void {
    std.debug.print("plis {s}\nPretty Little Init Script\n\n", .{build_options.version});
    printUsage();

    const help_string =
        \\Commands:
        \\  --init (-i)     Import flake, template and language's project initialization command
        \\  --flake (-f)    Import flake and direnv things
        \\  --license (-l)  Import license
        \\  --fetch         Fetch updates from your plis repo
        \\
        \\Options:
        \\  -h, --help     Print help
        \\  -v, --verison  Print version
    ;

    std.debug.print("\n{s}\n", .{help_string});
}
