#!/bin/sh
set -e

TOOLSDIR=${TOOLSDIR:-"$(cd "$(dirname "$0")" && pwd)"}
PROJECTROOT=${PROJECTROOT:-"${TOOLSDIR}/.."}
NAME=${NAME:-kfs}

cd "${PROJECTROOT}"

# build.zig installs the ELF to sysroot/boot/kfs
zig build

echo "[build.sh] Kernel built successfully at ${PROJECTROOT}/sysroot/boot/${NAME}"
