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
  if ! curl -sfL --max-time 20 "$url" -o "$cache_path"; then
    rm -f "$cache_path"
    echo "could not fetch $url" >&2
    exit 1
  fi
fi

echo "$cache_path"
