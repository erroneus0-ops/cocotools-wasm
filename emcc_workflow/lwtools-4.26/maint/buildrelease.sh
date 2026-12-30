#!/bin/bash
cd "`dirname "$0"`"
cd ..
pwd

# Fetch current version
PKGVER=`echo -e "#include \"common/version.h\"\nPACKAGE_STRING" | cc -E - | grep -v "^#" | cut -f2 -d\" | cut -f2 -d" "`
echo "Building lwtools $PKGVER distribution"

echo "Make clean copy"
mkdir "lwtools-$PKGVER"
hg clone . "lwtools-$PKGVER"

echo "Build tar file"
rm -rf "lwtools-$PKGVER/.hg"*
tar -czf "lwtools-$PKGVER.tar.gz" "lwtools-$PKGVER"

# Build win32 binaries
echo "Building win32 binaries"
mkdir "lwtools-$PKGVER-win32"
(
	cd "lwtools-$PKGVER"
	make clean
	make -R BUILDTPREFIX=i686-w64-mingw32- CC=i686-w64-mingw32-gcc
	cp */*.exe ../"lwtools-$PKGVER-win32"
)
zip -r "lwtools-$PKGVER-win32.zip" "lwtools-$PKGVER-win32"

# Build win64 binaries
echo "Building win64 binaries"
mkdir "lwtools-$PKGVER-win64"
(
	cd "lwtools-$PKGVER"
	make clean
	make -R BUILDTPREFIX=x86_64-w64-mingw32- CC=x86_64-w64-mingw32-gcc
	cp */*.exe ../"lwtools-$PKGVER-win64"
)
zip -r "lwtools-$PKGVER-win64.zip" "lwtools-$PKGVER-win64"

echo "Cleaning up"
rm -rf "lwtools-$PKGVER"
rm -rf "lwtools-$PKGVER-win32"
rm -rf "lwtools-$PKGVER-win64"
