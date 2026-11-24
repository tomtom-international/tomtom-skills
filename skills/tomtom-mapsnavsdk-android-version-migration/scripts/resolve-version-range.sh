#!/usr/bin/env bash
#
# © 2026 TomTom NV. All rights reserved.
#
# This software is the proprietary copyright of TomTom NV and its subsidiaries and may be
# used for internal evaluation purposes or commercial use strictly subject to separate
# license agreement between you and TomTom NV. If you are the licensee, you are only permitted
# to use this software in accordance with the terms of your license agreement. If you are
# not the licensee, you are not authorized to use this software in any manner and should
# immediately return or destroy it.
#

# Prints the ordered (oldest-first) list of minor-line entries between
# <source_version> and <target_version>, one per line, to stdout.
#
# Usage: resolve-version-range.sh <llms-txt-path> <source_version> <target_version>
#
# Exit codes:
#   0  success, versions_planned printed to stdout
#   2  source and target are identical (nothing to migrate)
#   3  downgrade: source is already at or past target
#   4  source or target minor line not found in the Releases list
#   5  source version is below minimum supported version (1.25)
#   1  usage error
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "usage: resolve-version-range.sh <llms-txt-path> <source_version> <target_version>" >&2
  exit 1
fi

llms_txt=$1
source_version=$2
target_version=$3

source_minor=${source_version%.*}
target_minor=${target_version%.*}
source_patch=${source_version##*.}
target_patch=${target_version##*.}

# Check minimum supported version (1.25)
source_major=${source_minor%%.*}
source_minor_num=${source_minor#*.}
if [ "$source_major" -lt 1 ] || { [ "$source_major" -eq 1 ] && [ "$source_minor_num" -lt 25 ]; }; then
  echo "source version $source_version is below minimum supported version 1.25" >&2
  echo "This skill only supports migrations from NavSDK 1.25 and newer" >&2
  exit 5
fi

# Ordered (newest-first) minor-line tokens from the "## Maps and Navigation
# SDK for Android" section's "Release notes X.Y" entries.
minors=$(awk '
  /^## Maps and Navigation SDK for Android/ { insec = 1; next }
  /^## / { insec = 0 }
  insec && /^- \[Release notes [0-9]/ {
    line = $0
    sub(/^- \[Release notes /, "", line)
    sub(/\].*/, "", line)
    print line
  }
' "$llms_txt")

index_of() {
  awk -v want="$1" '
    { if ($0 == want) { print NR - 1; found = 1; exit } }
    END { if (!found) exit 1 }
  ' <<< "$minors"
}

source_idx=$(index_of "$source_minor") || {
  echo "source minor line '$source_minor' not found in the Releases list" >&2
  exit 4
}
target_idx=$(index_of "$target_minor") || {
  echo "target minor line '$target_minor' not found in the Releases list" >&2
  exit 4
}

if [ "$source_minor" = "$target_minor" ]; then
  if [ "$source_patch" = "$target_patch" ]; then
    echo "source and target are identical ($source_version)" >&2
    exit 2
  fi
  if [ "$source_patch" -gt "$target_patch" ]; then
    echo "downgrade not supported ($source_version is newer than $target_version)" >&2
    exit 3
  fi
  echo "$source_minor"
  exit 0
fi

if [ "$source_idx" -lt "$target_idx" ]; then
  echo "downgrade not supported (source $source_version is newer than target $target_version)" >&2
  exit 3
fi

# versions_planned = entries from source's line through target's line:
# list indices target_idx..source_idx (newest-first order), reversed to
# oldest-first. Source line is included to cover any patches after source_patch.
awk -v lo="$target_idx" -v hi="$source_idx" '
  { lines[NR - 1] = $0 }
  END { for (i = hi; i >= lo; i--) print lines[i] }
' <<< "$minors"
