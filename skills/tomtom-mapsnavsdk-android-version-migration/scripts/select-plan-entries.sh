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
  echo "Usage: $0 <plan-path> <mode>" >&2
  echo "  mode: review | apply | applied" >&2
  echo "Outputs tab-separated: version, heading, confidence, status" >&2
  exit 1
}

[ $# -eq 2 ] || usage
plan_path="$1"
mode="$2"

[ "$mode" = "review" ] || [ "$mode" = "apply" ] || [ "$mode" = "applied" ] || usage
[ -f "$plan_path" ] || { echo "Plan file not found: $plan_path" >&2; exit 1; }

# Parse the plan file: extract version sections and their entries
current_version=""
current_heading=""
current_confidence=""
current_status=""
current_precondition_found=""

while IFS= read -r line; do
  # New version section
  if [[ "$line" =~ ^##[[:space:]]Version[[:space:]]([0-9]+\.[0-9]+) ]]; then
    current_version="${BASH_REMATCH[1]}"
    current_heading=""
    current_confidence=""
    current_status=""
    current_precondition_found=""

  # New entry heading
  elif [[ "$line" =~ ^###[[:space:]](.+)$ ]]; then
    # Output previous entry if complete
    if [ -n "$current_heading" ] && [ -n "$current_confidence" ] && [ -n "$current_status" ]; then
      case "$mode" in
        review)
          # Select: uncertain OR guide-fallback OR precondition not found
          if [ "$current_confidence" = "uncertain" ] || [ "$current_confidence" = "guide-fallback" ] || [ "$current_precondition_found" = "no" ]; then
            printf "%s\t%s\t%s\t%s\n" "$current_version" "$current_heading" "$current_confidence" "$current_status"
          fi
          ;;
        apply)
          # Select: Status pending AND Confidence not uncertain AND precondition found (or no precondition)
          if [ "$current_status" = "pending" ] && [ "$current_confidence" != "uncertain" ] && [ "$current_precondition_found" != "no" ]; then
            printf "%s\t%s\t%s\t%s\n" "$current_version" "$current_heading" "$current_confidence" "$current_status"
          fi
          ;;
        applied)
          # Select: Status applied
          if [ "$current_status" = "applied" ]; then
            printf "%s\t%s\t%s\t%s\n" "$current_version" "$current_heading" "$current_confidence" "$current_status"
          fi
          ;;
      esac
    fi

    # Start new entry
    current_heading="${BASH_REMATCH[1]}"
    current_confidence=""
    current_status=""
    current_precondition_found=""

  # Confidence field
  elif [[ "$line" =~ ^-[[:space:]]\*\*Confidence\*\*:[[:space:]]*([a-z-]+) ]]; then
    current_confidence="${BASH_REMATCH[1]}"

  # Status field
  elif [[ "$line" =~ ^-[[:space:]]\*\*Status\*\*:[[:space:]]*([a-z-]+) ]]; then
    current_status="${BASH_REMATCH[1]}"

  # Precondition found field (optional)
  elif [[ "$line" =~ ^-[[:space:]]\*\*Precondition[[:space:]]found[[:space:]]in[[:space:]]project\*\*:[[:space:]]*(yes|no) ]]; then
    current_precondition_found="${BASH_REMATCH[1]}"
  fi
done < "$plan_path"

# Output last entry if complete
if [ -n "$current_heading" ] && [ -n "$current_confidence" ] && [ -n "$current_status" ]; then
  case "$mode" in
    review)
      if [ "$current_confidence" = "uncertain" ] || [ "$current_confidence" = "guide-fallback" ] || [ "$current_precondition_found" = "no" ]; then
        printf "%s\t%s\t%s\t%s\n" "$current_version" "$current_heading" "$current_confidence" "$current_status"
      fi
      ;;
    apply)
      if [ "$current_status" = "pending" ] && [ "$current_confidence" != "uncertain" ] && [ "$current_precondition_found" != "no" ]; then
        printf "%s\t%s\t%s\t%s\n" "$current_version" "$current_heading" "$current_confidence" "$current_status"
      fi
      ;;
    applied)
      if [ "$current_status" = "applied" ]; then
        printf "%s\t%s\t%s\t%s\n" "$current_version" "$current_heading" "$current_confidence" "$current_status"
      fi
      ;;
  esac
fi

# Exit 2 if no entries found
[ -n "$current_version" ] || { echo "No version sections found in plan" >&2; exit 2; }
