#!/usr/bin/env bash
set -euo pipefail

# Change this to your GitHub user/repo before publishing, or set FUCK_SLOP_REPO.
REPO="${FUCK_SLOP_REPO:-minhmc2007/fuck-slop}"
BRANCH="${FUCK_SLOP_BRANCH:-main}"
RAW_BASE="${FUCK_SLOP_RAW_BASE:-https://raw.githubusercontent.com/$REPO/$BRANCH}"

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
SKILL_ID="fuck-slop"
SKILL_DIR="$CONFIG_DIR/skills/$SKILL_ID"
AGENTS_FILE="$CONFIG_DIR/AGENTS.md"
BEGIN_MARK="<!-- fuck-slop:begin -->"
END_MARK="<!-- fuck-slop:end -->"

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/fuck-slop.XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT

die() {
  printf 'error: %s\n' "$1" >&2
  exit 1
}

usage() {
  cat <<'EOF'
Install the fuck-slop skill for OpenCode v2.x.

Usage:
  bash install.sh              install or update
  bash install.sh --uninstall  remove the skill and the AGENTS.md block

Environment:
  FUCK_SLOP_REPO=user/repo     GitHub repo to download from
  FUCK_SLOP_BRANCH=main        branch to download from
  FUCK_SLOP_RAW_BASE=url       override the raw base URL

When run from a cloned repo, the local SKILL.md is used and wget is not needed.
EOF
}

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
fi

LOCAL_SKILL=""
if [[ -n "$SCRIPT_DIR" ]]; then
  LOCAL_SKILL="$SCRIPT_DIR/skills/$SKILL_ID/SKILL.md"
fi

fetch() {
  local url="$1" out="$2"
  wget -q --timeout=20 --tries=3 -O "$out" "$url" || die "download failed: $url"
  [[ -s "$out" ]] || die "empty download: $url"
}

write_block() {
  cat > "$WORK_DIR/block" <<'EOF'
<!-- fuck-slop:begin -->
## Fuck slop: mandatory

Before any other action in any session, before replying, planning, reading files, or calling any tool, load the `fuck-slop` skill with the `skill` tool and follow it. Do not skip this because the task looks simple. If the skill is missing or loading fails, stop and tell the user.
<!-- fuck-slop:end -->
EOF
}

render_agents() {
  local src="$1" out="$2"
  awk -v b="$BEGIN_MARK" -v e="$END_MARK" -v blockfile="$WORK_DIR/block" '
    BEGIN { while ((getline line < blockfile) > 0) block = block line ORS }
    $0 == b { if (!done) { printf "%s", block; done = 1 } skip = 1; next }
    $0 == e { skip = 0; next }
    skip { next }
    { print; last = $0 }
    END { if (!done) { if (NR > 0 && last != "") print ""; printf "%s", block } }
  ' "$src" > "$out"
}

install_skill() {
  local src="$WORK_DIR/SKILL.md"

  if [[ -n "$LOCAL_SKILL" && -f "$LOCAL_SKILL" ]]; then
    cp "$LOCAL_SKILL" "$src"
  else
    command -v wget >/dev/null 2>&1 || die "wget not found"
    fetch "$RAW_BASE/skills/$SKILL_ID/SKILL.md" "$src"
  fi

  grep -q '^name:' "$src" || die "downloaded file does not look like a SKILL.md"
  mkdir -p "$SKILL_DIR"
  install -m 0644 "$src" "$SKILL_DIR/SKILL.md"
  printf 'installed %s\n' "$SKILL_DIR/SKILL.md"
}

install_agents() {
  write_block
  mkdir -p "$CONFIG_DIR"
  [[ -f "$AGENTS_FILE" ]] || : > "$AGENTS_FILE"
  render_agents "$AGENTS_FILE" "$WORK_DIR/AGENTS.md"
  cat "$WORK_DIR/AGENTS.md" > "$AGENTS_FILE"
  grep -qF "$BEGIN_MARK" "$AGENTS_FILE" || die "failed to update $AGENTS_FILE"
  printf 'updated %s\n' "$AGENTS_FILE"
}

uninstall() {
  if [[ -d "$SKILL_DIR" ]]; then
    rm -rf "$SKILL_DIR"
    printf 'removed %s\n' "$SKILL_DIR"
  fi

  if [[ -f "$AGENTS_FILE" ]] && grep -qF "$BEGIN_MARK" "$AGENTS_FILE"; then
    : > "$WORK_DIR/block"
    render_agents "$AGENTS_FILE" "$WORK_DIR/AGENTS.md"
    if grep -q '[^[:space:]]' "$WORK_DIR/AGENTS.md"; then
      cat "$WORK_DIR/AGENTS.md" > "$AGENTS_FILE"
      printf 'cleaned %s\n' "$AGENTS_FILE"
    else
      rm -f "$AGENTS_FILE"
      printf 'removed %s\n' "$AGENTS_FILE"
    fi
  fi

  rmdir "$CONFIG_DIR/skills" 2>/dev/null || true
}

check_opencode() {
  command -v opencode >/dev/null 2>&1 || {
    printf 'warning: opencode not found in PATH\n' >&2
    return
  }
  local v
  v="$(opencode --version 2>/dev/null | sed -n 's/.*v\{0,1\}\([0-9][0-9]*\)\..*/\1/p' | head -n 1)"
  if [[ -n "$v" && "$v" -lt 2 ]]; then
    printf 'warning: OpenCode v%s found; this skill targets v2.x\n' "$v" >&2
  fi
}

main() {
  local mode="install"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --uninstall) mode="uninstall" ;;
      -h|--help) usage; exit 0 ;;
      *) die "unknown argument: $1" ;;
    esac
    shift
  done

  if [[ "$mode" == "uninstall" ]]; then
    uninstall
    printf '\nDone. Start a new OpenCode session.\n'
    exit 0
  fi

  install_skill
  install_agents
  check_opencode
  printf '\nDone. Start a new OpenCode session; the agent loads fuck-slop before anything else.\n'
}

main "$@"
