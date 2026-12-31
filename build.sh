#!/usr/bin/env bash
set -euo pipefail

src=$(realpath "$1")
out=$(realpath "$2")
CC=$(realpath -s "$(command -v "$3")")
AR=$(realpath -s "$(command -v "$4")")
export CC AR
shift 4
case "$("$CC" "$@" -dumpmachine)" in
    x86_64*-linux*) target=linux-x86_64 ;;
    aarch64*-linux*) target=linux-aarch64 ;;
    *) echo "OpenSSL requires a Linux x86-64 or AArch64 target" >&2; exit 1 ;;
esac

# Configure chooses assembly sources and generates the platform headers.
# Both archives and DSOs use the same position-independent objects.
export CFLAGS="$* -fPIC"
cd "$BUCK_SCRATCH_PATH"
perl "$src/Configure" "$target" shared no-module no-tests no-docs \
    --prefix=/usr --openssldir=/etc/ssl
# Keep $ORIGIN literal through Make and the shell so the loader finds
# the sibling DSO even when --as-needed drops it from the executable.
printf '%s\n' '-rpath' '$ORIGIN' > runpath.rsp
make -s -j6 build_libs LDFLAGS="-Wl,@$PWD/runpath.rsp"
mkdir -p "$out/include/openssl"
cp "$src"/include/openssl/*.h include/openssl/*.h "$out/include/openssl/"
cp libcrypto.a libssl.a libcrypto.so.3 libssl.so.3 "$out/"
