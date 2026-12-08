#!/usr/bin/env bash

# Zips the iOS and macOS binaries for Swift Package Manager and writes the
# version and checksums into the Package.swift manifests of the realm package.
#
# Usage: package-spm.sh [<binary-dir>]
#   Without <binary-dir> the official binaries are downloaded from static.realm.io
#   and verified against the checksums pinned below.
#   With <binary-dir> your own build is packaged instead. It must hold
#   ios/realm_dart.xcframework and macos/librealm_dart.dylib.
#
# Upload the resulting zips to the GitHub release tagged with the version.

set -e
set -o pipefail

# SHA-256 of https://static.realm.io/downloads/dart/<version>/<platform>.tar.gz
# Add the new version here when upgrading.
PINNED="
20.2.0 ios 7f762ed313b2cab7b6a4e82e1eace89967268b5ac447c406505213623a6f305e
20.2.0 macos 261ef4afcd6939d883e8b6732704b380195afd43a08c608866b6cb08d2f11ab2
"

BINARY_DIR=${1:+$(cd "$1" && pwd)}
cd "$(dirname "$0")/.."
VERSION=$(awk '/^version:/ { print $2 }' ../realm/pubspec.yaml)
OUTPUT_DIR="$(pwd)/binary/spm"

rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR/ios" "$OUTPUT_DIR/macos"

if [ -z "$BINARY_DIR" ]; then
    BINARY_DIR=$(mktemp -d)
    trap 'rm -rf "$BINARY_DIR"' EXIT

    for platform in ios macos; do
        expected=$(echo "$PINNED" | awk -v v="$VERSION" -v p="$platform" '$1 == v && $2 == p { print $3 }')
        if [ -z "$expected" ]; then
            echo "No pinned checksum for $platform $VERSION" >&2
            exit 1
        fi
        archive="$BINARY_DIR/$platform.tar.gz"
        curl -fsSL -o "$archive" "https://static.realm.io/downloads/dart/$VERSION/$platform.tar.gz"
        echo "$expected  $archive" | shasum -a 256 -c -
        mkdir "$BINARY_DIR/$platform"
        tar -xzf "$archive" -C "$BINARY_DIR/$platform"
    done
fi

cp -R "$BINARY_DIR/ios/realm_dart.xcframework" "$OUTPUT_DIR/ios/"
# Swift Package Manager cannot consume a bare dylib
xcodebuild -create-xcframework \
    -library "$BINARY_DIR/macos/librealm_dart.dylib" \
    -output "$OUTPUT_DIR/macos/realm_dart.xcframework"

# The binaries are redistributed, so their licenses have to travel with them
CORE_COMMIT=$(git ls-tree HEAD src/realm-core | awk '{ print $3 }')
curl -fsSL -o "$OUTPUT_DIR/THIRD-PARTY-NOTICES" \
    "https://raw.githubusercontent.com/realm/realm-core/$CORE_COMMIT/THIRD-PARTY-NOTICES"

for platform in ios macos; do
    cp ../../LICENSE "$OUTPUT_DIR/THIRD-PARTY-NOTICES" "$OUTPUT_DIR/$platform/realm_dart.xcframework/"
    zip_file="$OUTPUT_DIR/realm_dart-$platform.xcframework.zip"
    (cd "$OUTPUT_DIR/$platform" && zip -qry "$zip_file" realm_dart.xcframework)
    checksum=$(shasum -a 256 "$zip_file" | cut -d ' ' -f 1)

    sed -i '' \
        -e "s/^let binaryVersion = .*/let binaryVersion = \"$VERSION\"/" \
        -e "s/^let binaryChecksum = .*/let binaryChecksum = \"$checksum\"/" \
        "../realm/$platform/realm/Package.swift"
    echo "$zip_file $checksum"
done
