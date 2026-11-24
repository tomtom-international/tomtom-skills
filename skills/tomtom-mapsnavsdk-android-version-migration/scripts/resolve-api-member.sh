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
