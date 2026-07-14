#!/usr/bin/env bash
# rename.sh — one-shot placeholder replacer for the jind-ai notifier plugin template.
#
# Usage:
#   ./scripts/rename.sh github.com/<owner>/<repo> [<plugin-name>]
#
# When <plugin-name> is omitted, it is derived from <repo> by stripping a
# leading "jind-ai-plugin-" (or "jind-ai-") prefix if present, else the raw
# <repo> is used. The name must match ^[a-z][a-z0-9-]{1,63}$ (jin's rule).

set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
  echo "usage: $0 github.com/<owner>/<repo> [<plugin-name>]" >&2
  exit 2
fi

module_path="$1"
if [[ ! "$module_path" =~ ^github\.com/[^/]+/[^/]+$ ]]; then
  echo "error: module path must be of the form github.com/<owner>/<repo> (got: $module_path)" >&2
  exit 2
fi
owner="${module_path#github.com/}"
owner="${owner%%/*}"
repo="${module_path##*/}"

if [[ $# -eq 2 ]]; then
  plugin_name="$2"
else
  plugin_name="${repo#jind-ai-plugin-}"
  plugin_name="${plugin_name#jind-ai-}"
fi

if [[ ! "$plugin_name" =~ ^[a-z][a-z0-9-]{1,63}$ ]]; then
  echo "error: plugin name '$plugin_name' must match ^[a-z][a-z0-9-]{1,63}\$" >&2
  echo "hint: pass an explicit name as the second argument" >&2
  exit 2
fi

root="$(cd "$(dirname "$0")/.." && pwd)"

# Files that may reference the module path placeholder.
module_files=(
  "$root/go.mod"
  "$root/jind-ai-plugin.yaml"
  "$root/README.md"
)

# Files that may reference the plugin-name placeholder (my-notifier).
name_files=(
  "$root/jind-ai-plugin.yaml"
  "$root/README.md"
)

for f in "${module_files[@]}"; do
  [[ -f "$f" ]] || continue
  # Portable in-place edit (BSD/GNU sed).
  sed -i.bak "s|github.com/OWNER/REPO|$module_path|g" "$f"
  rm -f "$f.bak"
done

for f in "${name_files[@]}"; do
  [[ -f "$f" ]] || continue
  sed -i.bak "s|my-notifier|$plugin_name|g" "$f"
  rm -f "$f.bak"
done

cat <<EOF
Renamed:
  module: github.com/OWNER/REPO  ->  $module_path
  plugin: my-notifier            ->  $plugin_name

Next:
  make build
  jin plugin install --link .
EOF
