const std = @import("std");
const libft = @import("libft.zig");
const Colors = @import("types.zig").Colors;
const Arg = libft.PrintkArg;

// Multiboot entry point + header (port of asm/boot.asm).
comptime {
    asm (
        \\.set MBALIGN, 1 << 0
        \\.set MEMINFO, 1 << 1
        \\.set FLAGS,   MBALIGN | MEMINFO
        \\.set MAGIC,   0x1BADB002
        \\.set CHECKSUM, -(MAGIC + FLAGS)
        \\
        \\.section .multiboot,"a"
        \\.align 4
        \\.long MAGIC
        \\.long FLAGS
        \\.long CHECKSUM
        \\
        \\.section .bss
        \\.align 16
        \\stack_bottom:
        \\.skip 16384
        \\stack_top:
        \\
        \\.section .text
        \\.global _start
        \\.type _start, @function
        \\_start:
        \\    mov $stack_top, %esp
        \\    push %ebx
        \\    push %eax
        \\    call kernel_main
        \\1:  cli
        \\    hlt
        \\    jmp 1b
    );
}

pub const panic = std.debug.no_panic;

export fn kernel_main(_: u32, _: u32) callconv(.c) noreturn {
    libft.clearScreen();
    libft.printk("%s\n", .LightMagenta, &.{.{ .str = "Hello World" }});
    libft.printk("Positive: %d\n", .White, &.{.{ .int = 42 }});
    libft.printk("Negative: %d\n", .White, &.{.{ .int = -123 }});
    libft.printk("Zero: %d\n", .White, &.{.{ .int = 0 }});
    libft.printk("String: %s\n", .Green, &.{.{ .str = "Hello KFS" }});
    libft.printk("%s = %d\n", .Cyan, &.{ .{ .str = "answer" }, .{ .int = 42 } });
    libft.printk("100%% done\n", .Red, &.{});
    libft.printk("unknown flag: %z\n", .Magenta, &.{});
    libft.printk("[%s] count=%d status=%s\n", .LightBlue, &.{
        .{ .str = "INFO" },
        .{ .int = 7 },
        .{ .str = "OK" },
    });
    libft.printk("\n\n", .Black, &.{});
    libft.printk("##  ##  ######\n", .Red, &.{});
    libft.printk("##  ##      ##\n", .Green, &.{});
    libft.printk("######    ##  \n", .Magenta, &.{});
    libft.printk("    ##   ##   \n", .LightBlue, &.{});
    libft.printk("    ##  ######\n", .Yellow, &.{});

    while (true) {}
}
