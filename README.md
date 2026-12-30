# ZigKFS1

Port en Zig de [KFS-1](../KFS-1) (Kernel From Scratch, premier jalon), initialement écrit en Rust.

## Correspondance Rust -> Zig

| Rust (KFS-1)                  | Zig (ZigKFS1)                              |
|-------------------------------|--------------------------------------------|
| `src/lib.rs` (`kernel_main`)  | `src/main.zig`                             |
| `src/libft.rs`                | `src/libft.zig`                            |
| `src/types.rs`                | `src/types.zig`                            |
| `asm/boot.asm` (NASM)         | `comptime { asm(...) }` dans `src/main.zig`|
| `Cargo.toml`, `i386-kfs.json` | `build.zig` (cible `x86-freestanding`)     |
| `rust-toolchain.toml`         | Zig 0.17.1                                 |
| `ld` + `nasm` dans build.sh   | `zig build` (linker script `linker.ld`)    |

Le header Multiboot et `_start` sont maintenant de l'assembleur global dans `main.zig`, donc plus besoin de NASM.

## Build

```sh
zig build            # produit sysroot/boot/kfs (ELF32 Multiboot)
make iso             # ISO bootable via Docker (GRUB + xorriso)
make run             # QEMU avec VNC sur localhost:5900
```

Test rapide avec QEMU installé en local :

```sh
qemu-system-i386 -kernel sysroot/boot/kfs
```
