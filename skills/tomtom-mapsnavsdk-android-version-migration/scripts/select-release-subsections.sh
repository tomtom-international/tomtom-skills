#!/usr/bin/env bash
#
# © 2026 TomTom International BV. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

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
