#!/bin/bash
# patch_libnative.sh TOOLSHED_DIR OUT_DIR
#
# Writes Emscripten-compatible copies of toolshed's libnativegs.c and
# libnativess.c to OUT_DIR. The only change is path->fd->_fileno (a glibc
# struct field) -> fileno(path->fd) (the portable call). The vendored source
# is left alone, and each new release's own code is what gets built.
#
# These replace the old native_stubs.c, whose "not supported" stubs made every
# copy from a native file report success while writing no data.
set -e
for f in libnativegs.c libnativess.c; do
    sed 's/path->fd->_fileno/fileno(path->fd)/g' "$1/libnative/$f" > "$2/$f"
    if ! grep -q 'fileno(path->fd)' "$2/$f" || grep -q -- '->_fileno' "$2/$f"; then
        echo "ERROR: $f no longer matches the expected _fileno pattern; review patch_libnative.sh"
        exit 1
    fi
done
