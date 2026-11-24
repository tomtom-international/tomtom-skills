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

# Fetches <url> into <cache_dir>, or reuses it if already cached, and prints
# the resulting cache file path to stdout. Exits non-zero with a message on
# stderr if the fetch fails; nothing is left behind on a failed fetch.
#
# Usage: fetch-doc.sh <url> <cache_dir>
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: fetch-doc.sh <url> <cache_dir>" >&2
  exit 1
fi

url=$1
cache_dir=$2

# Strip the scheme and host, drop the leading slash, then replace every
# remaining "/" with "-" — e.g. ".../releases/versions/2.4.md" becomes
# "navigation-android-releases-versions-2.4.md".
path=${url#*://}
path=${path#*/}
filename=${path//\//-}

mkdir -p "$cache_dir"
cache_path="$cache_dir/$filename"

if [ ! -f "$cache_path" ]; then
  if ! curl -sf --max-time 20 "$url" -o "$cache_path"; then
    rm -f "$cache_path"
    echo "could not fetch $url" >&2
    exit 1
  fi
fi

echo "$cache_path"
