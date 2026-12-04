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

# Resolves an API member's real current signature from a generated
# API-reference pages.json index.
#
# Usage: resolve-api-member.sh <pages-json-path> <fqn>
#
# Exit codes:
#   0  exactly one match: its `name` field printed to stdout
#   2  no match (mark the change `uncertain`)
#   3  multiple matches (an overload set): each candidate's `name` field
#      printed to stdout, one per line (mark the change `uncertain` and
#      list the candidates in "Needs your review" for the integrator)
#   1  usage error
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: resolve-api-member.sh <pages-json-path> <fqn>" >&2
  exit 1
fi

pages_json=$1
fqn=$2

matches=$( (grep -o "{\"name\":\"[^{}]*\"description\":\"$fqn\"[^{}]*}" "$pages_json" || true) \
  | sed -E 's/^\{"name":"([^"]*)".*$/\1/')

count=$(printf '%s' "$matches" | grep -c . || true)

if [ "$count" -eq 0 ]; then
  echo "no match for '$fqn' in $pages_json" >&2
  exit 2
fi

printf '%s\n' "$matches"

if [ "$count" -gt 1 ]; then
  exit 3
fi
