#!/bin/bash
# Builds the pinned x86_64 xodus-cli used by the Intel macOS launcher.
# Needs rustup, protobuf and cmake.
set -euo pipefail
WORK="${1:?work dir}"
OUT="${2:?out dir}"
REV="64d39eb87a56-p7-intel"
SOURCE_COMMIT="07f2527b6fdd3ab8cd53900765835a985b36be9e"
TARGET="x86_64-apple-darwin"
TREE="$WORK/xodus"

mkdir -p "$WORK"
if [ ! -d "$TREE/.git" ]; then
  git clone -q https://github.com/flarialmc/xodus "$TREE"
fi

git -C "$TREE" fetch -q origin "$SOURCE_COMMIT"
git -C "$TREE" checkout -q --detach FETCH_HEAD
cargo build --release --manifest-path "$TREE/Cargo.toml" --target "$TARGET" \
  -p xodus-cli --features xodus/key-chain-file --locked

PKG="$WORK/pkg"
rm -rf "$PKG"
mkdir -p "$PKG"
cp "$TREE/target/$TARGET/release/xodus-cli" "$PKG/xodus-cli"
lipo -verify_arch x86_64 "$PKG/xodus-cli"
cp "$TREE/LICENSE" "$PKG/"
printf '%s\n' "xodus-cli $REV, GPL-3.0." \
  "Source: https://github.com/flarialmc/xodus/commit/$SOURCE_COMMIT" > "$PKG/SOURCE.txt"

mkdir -p "$OUT"
ARCHIVE="$OUT/xodus-cli-$REV-macos-x86_64.tar.gz"
tar -C "$PKG" -czf "$ARCHIVE" .
shasum -a 256 "$ARCHIVE"
