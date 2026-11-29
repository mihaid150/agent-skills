#!/usr/bin/env bash
# Symlink each skill from this repo into ~/.claude/skills and ~/.codex/skills (Linux/macOS).
# Without --force: skips existing real folders. With --force: moves them to a backup first.
# graphify is skipped: on Linux/macOS run `graphify install` (and `--platform codex`) instead.
set -u

force=0
[ "${1:-}" = "--force" ] && force=1

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
repo_skills="$repo_root/skills"
stamp="$(date +%Y%m%d-%H%M%S)"
skip="graphify"

for root in "$HOME/.claude/skills" "$HOME/.codex/skills"; do
  mkdir -p "$root"
  for skill in "$repo_skills"/*/; do
    name="$(basename "$skill")"
    target="${skill%/}"
    link="$root/$name"

    if [ "$name" = "$skip" ]; then echo "skip    $link (use: graphify install)"; continue; fi

    if [ -L "$link" ]; then
      if [ "$(readlink "$link")" = "$target" ]; then echo "ok      $link"; continue; fi
      rm "$link"  # symlink to another place: remove only the link
    elif [ -e "$link" ]; then
      if [ "$force" -eq 0 ]; then echo "SKIP    $link (real folder; rerun with --force)"; continue; fi
      backup="$root-backup-$stamp"
      mkdir -p "$backup"
      mv "$link" "$backup/$name"
      echo "backup  $link -> $backup"
    fi

    if ln -s "$target" "$link"; then echo "linked  $link"; else echo "FAILED  $link"; fi
  done
done

# Keep one concise, version-controlled engineering gateway in both global steering files.
start_marker='<!-- agent-skills:engineering-flow:start -->'
end_marker='<!-- agent-skills:engineering-flow:end -->'
steering_file="$repo_root/steering/engineering-flow.md"

for file in "$HOME/.codex/AGENTS.md" "$HOME/.claude/CLAUDE.md"; do
  mkdir -p "$(dirname "$file")"
  tmp_file="$(mktemp)"
  if [ -f "$file" ]; then
    awk -v start="$start_marker" -v end="$end_marker" '
      $0 == start { skipping=1; next }
      $0 == end { skipping=0; next }
      !skipping { print }
    ' "$file" > "$tmp_file"
  fi
  {
    awk '
      { lines[NR]=$0 }
      END {
        last=NR
        while (last > 0 && lines[last] == "") last--
        for (i=1; i<=last; i++) print lines[i]
      }
    ' "$tmp_file"
    printf '\n\n%s\n' "$start_marker"
    cat "$steering_file"
    printf '%s\n' "$end_marker"
  } > "$file"
  rm -f "$tmp_file"
  echo "steered $file"
done
