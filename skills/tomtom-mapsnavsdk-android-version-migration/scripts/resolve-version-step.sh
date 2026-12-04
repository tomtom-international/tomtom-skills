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

set -euo pipefail

usage() {
  echo "Usage: $0 <source_version> <target_version> <this_minor_line> <previous_version|none>" >&2
  echo "Outputs:" >&2
  echo "  step_type=minor|major" >&2
  echo "  min_patch=N|none" >&2
  echo "  max_patch=N|none" >&2
  exit 1
}

[ $# -eq 4 ] || usage

source_version="$1"
target_version="$2"
this_minor_line="$3"
previous_version="$4"

# Parse version numbers
parse_version() {
  local ver="$1"
  echo "${ver%%.*}" "${ver#*.}"
}

read this_major this_minor_patch <<< "$(parse_version "$this_minor_line")"
this_minor="${this_minor_patch%%.*}"

read source_major source_minor_patch <<< "$(parse_version "$source_version")"
source_minor="${source_minor_patch%%.*}"
source_patch="${source_minor_patch#*.}"

read target_major target_minor_patch <<< "$(parse_version "$target_version")"
target_minor="${target_minor_patch%%.*}"
target_patch="${target_minor_patch#*.}"

# Determine step type: compare leading (major) digit with previous version
if [ "$previous_version" = "none" ]; then
  # First step: compare with source_version
  prev_major="$source_major"
else
  read prev_major _ <<< "$(parse_version "$previous_version")"
fi

if [ "$this_major" = "$prev_major" ]; then
  step_type="minor"
else
  step_type="major"
fi

# Determine patch bounds based on which line this is
if [ "$this_major" = "$source_major" ] && [ "$this_minor" = "$source_minor" ] && \
   [ "$this_major" = "$target_major" ] && [ "$this_minor" = "$target_minor" ]; then
  # Same-line run: source and target on same minor line
  min_patch="$source_patch"
  max_patch="$target_patch"

elif [ "$this_major" = "$source_major" ] && [ "$this_minor" = "$source_minor" ] && \
     ! ([ "$this_major" = "$target_major" ] && [ "$this_minor" = "$target_minor" ]); then
  # Source's line but not target's: min is source patch, max is none
  min_patch="$source_patch"
  max_patch="none"

elif [ "$this_major" = "$target_major" ] && [ "$this_minor" = "$target_minor" ] && \
     ! ([ "$this_major" = "$source_major" ] && [ "$this_minor" = "$source_minor" ]); then
  # Target's line but not source's: min is none, max is target patch
  min_patch="none"
  max_patch="$target_patch"

else
  # Intermediate line: fully passed through
  min_patch="none"
  max_patch="none"
fi

# Output
echo "step_type=$step_type"
echo "min_patch=$min_patch"
echo "max_patch=$max_patch"
