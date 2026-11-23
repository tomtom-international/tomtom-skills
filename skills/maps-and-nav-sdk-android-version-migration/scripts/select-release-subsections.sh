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

# Prints the text of every "# Version X.Y.Z[-suffix]" subsection of a cached
# release-note file whose patch number Z is > <min-patch> (exclusive, skip the
# check with "none") and <= <max-patch> (inclusive, skip the check with
# "none"). "none" for both prints every subsection unchanged.
#
# Usage: select-release-subsections.sh <release-note-path> <min-patch|none> <max-patch|none>
set -euo pipefail

if [ "$#" -ne 3 ]; then
  echo "usage: select-release-subsections.sh <release-note-path> <min-patch|none> <max-patch|none>" >&2
  exit 1
fi

path=$1
min_patch=$2
max_patch=$3

awk -v min="$min_patch" -v max="$max_patch" '
  function patch_of(v,    n, parts) {
    n = split(v, parts, ".")
    return parts[n] + 0
  }
  function in_range(p) {
    if (min != "none" && p <= (min + 0)) return 0
    if (max != "none" && p > (max + 0)) return 0
    return 1
  }
  /^# Version / {
    if (keep && buf != "") printf "%s", buf
    p = patch_of($3)
    keep = in_range(p)
    buf = keep ? $0 "\n" : ""
    next
  }
  { if (keep) buf = buf $0 "\n" }
  END { if (keep && buf != "") printf "%s", buf }
' "$path"
