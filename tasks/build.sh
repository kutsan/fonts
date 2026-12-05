#!/usr/bin/env bash

set -o errexit -o nounset -o pipefail
shopt -s inherit_errexit nullglob
IFS=$'\n\t'

PROJECT_ROOT=$(git rev-parse --show-toplevel)
readonly PROJECT_ROOT
readonly RECIPIENTS_PATH="$PROJECT_ROOT/tasks/recipients.txt"
readonly SOURCE_DIRECTORY="$PROJECT_ROOT/src"
readonly DISTRIBUTION_DIRECTORY="$PROJECT_ROOT/dist"
readonly ENCRYPTED_ARCHIVE_PATH="$DISTRIBUTION_DIRECTORY/fonts.tar.gz.age"

mkdir -p -- "$DISTRIBUTION_DIRECTORY"
cd -- "$SOURCE_DIRECTORY"
font_files=(*.ttf)
readonly font_files

((${#font_files[@]} > 0)) || {
	printf 'No .ttf files found in %s\n' "$SOURCE_DIRECTORY" >&2
	exit 1
}

tar --create --gzip --file - -- "${font_files[@]}" |
	age --recipients-file "$RECIPIENTS_PATH" --output "$ENCRYPTED_ARCHIVE_PATH"

printf 'Encrypted %s fonts into %s\n' "${#font_files[@]}" "$ENCRYPTED_ARCHIVE_PATH"
