const std = @import("std");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);

    if (args.len < 3) {
        const usage =
            \\Usage: ntimer [option] [number]
            \\Options:
            \\  -s    Seconds
            \\  -m    Minutes
            \\Example: ntimer -m 2
            \\
        ;
        _ = try std.posix.write(std.posix.STDOUT_FILENO, usage);
        std.process.exit(1);
    }

    const flag = args[1];
    const value = std.fmt.parseInt(u64, args[2], 10) catch {
        _ = try std.posix.write(std.posix.STDERR_FILENO, "Invalid number provided.\n");
        return;
    };

    var remaining: u64 = if (std.mem.eql(u8, flag, "-m")) value * 60 else value;

    while (remaining > 0) : (remaining -= 1) {
        const mins = remaining / 60;
        const secs = remaining % 60;

        var buf: [64]u8 = undefined;
        const msg = try std.fmt.bufPrint(&buf, "\rRemaining: {d:0>2}:{d:0>2} ", .{ mins, secs });

        _ = try std.posix.write(std.posix.STDOUT_FILENO, msg);

        // FIXED: Zig 0.16.0-dev nanosleep just takes (seconds, nanoseconds) as raw numbers!
        std.posix.nanosleep(1, 0);
    }

    // Terminal bell \x07
    _ = try std.posix.write(std.posix.STDOUT_FILENO, "\rTime's up! \x07\n");
}
