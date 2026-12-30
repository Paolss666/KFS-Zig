const types = @import("types.zig");
const Colors = types.Colors;

const VGA_WIDTH: usize = 80;
const VGA_HEIGHT: usize = 25;

var cursor_col: usize = 0;
var cursor_row: usize = 0;

pub const PrintkArg = union(enum) {
    int: i32,
    str: []const u8,
};

pub fn strlen(s: []const u8) usize {
    var len: usize = 0;
    while (len < s.len and s[len] != 0) len += 1;
    return len;
}

pub fn strcmp(s1: []const u8, s2: []const u8) i32 {
    var i: usize = 0;
    while (true) : (i += 1) {
        const c1: i32 = if (i < s1.len) s1[i] else 0;
        const c2: i32 = if (i < s2.len) s2[i] else 0;
        if (c1 != c2 or c1 == 0) return c1 - c2;
    }
}

pub fn putchar(c: u8, color: Colors, pos: usize) void {
    if (pos >= VGA_WIDTH * VGA_HEIGHT) return;
    types.VGA_BUFFER[pos * 2] = c;
    types.VGA_BUFFER[pos * 2 + 1] = @intFromEnum(color);
}

pub fn putstr(s: []const u8, color: Colors, start_pos: usize) void {
    var pos = start_pos;
    for (s) |c| {
        if (c == 0) break;
        if (c == '\n') {
            pos = (pos / VGA_WIDTH + 1) * VGA_WIDTH;
        } else {
            putchar(c, color, pos);
            pos += 1;
        }
    }
}

pub fn putnbr(n: isize, color: Colors, pos: usize) usize {
    var p = pos;
    if (n < 0) {
        putchar('-', color, p);
        p += 1;
    }
    return putunbr(@abs(n), color, p);
}

fn putunbr(n: usize, color: Colors, pos: usize) usize {
    if (n > 9) {
        const cur_pos = putunbr(n / 10, color, pos);
        return putunbr(n % 10, color, cur_pos);
    }
    putchar('0' + @as(u8, @intCast(n)), color, pos);
    return pos + 1;
}

// Supported formats: %d (int), %s (string), %% (a literal '%').
// Any other "%x" is printed as-is.
pub fn printk(format: []const u8, color: Colors, args: []const PrintkArg) void {
    var next_arg: usize = 0;
    var i: usize = 0;

    while (i < format.len) : (i += 1) {
        // Normal character (or a '%' at the very end): just print it.
        if (format[i] != '%' or i + 1 == format.len) {
            printkChar(format[i], color);
            continue;
        }

        i += 1; // move onto the character after '%'
        switch (format[i]) {
            '%' => printkChar('%', color),
            'd' => {
                if (next_arg < args.len and args[next_arg] == .int)
                    printkNbr(args[next_arg].int, color);
                next_arg += 1;
            },
            's' => {
                if (next_arg < args.len and args[next_arg] == .str)
                    printkStr(args[next_arg].str, color);
                next_arg += 1;
            },
            else => {
                printkChar('%', color);
                printkChar(format[i], color);
            },
        }
    }
}

fn newline() void {
    cursor_col = 0;
    cursor_row += 1;
    if (cursor_row >= VGA_HEIGHT) {
        scroll();
        cursor_row = VGA_HEIGHT - 1;
    }
}

/// Shift every row up by one and blank the last row.
fn scroll() void {
    const cells = VGA_WIDTH * (VGA_HEIGHT - 1);
    for (0..cells * 2) |i| types.VGA_BUFFER[i] = types.VGA_BUFFER[i + VGA_WIDTH * 2];
    for (cells..VGA_WIDTH * VGA_HEIGHT) |i| putchar(' ', .Black, i);
}

pub fn printkChar(c: u8, color: Colors) void {
    if (c == '\n') {
        newline();
    } else {
        putchar(c, color, cursor_row * VGA_WIDTH + cursor_col);
        cursor_col += 1;
        if (cursor_col >= VGA_WIDTH) newline();
    }
}

pub fn printkStr(s: []const u8, color: Colors) void {
    for (s) |c| {
        if (c == 0) break;
        printkChar(c, color);
    }
}

pub fn printkNbr(n: i64, color: Colors) void {
    if (n < 0) printkChar('-', color);
    printkUnbr(@abs(n), color);
}

fn printkUnbr(n: u64, color: Colors) void {
    if (n > 9) printkUnbr(n / 10, color);
    printkChar('0' + @as(u8, @intCast(n % 10)), color);
}

pub fn clearScreen() void {
    for (0..VGA_WIDTH * VGA_HEIGHT) |i| putchar(' ', .Black, i);
}
