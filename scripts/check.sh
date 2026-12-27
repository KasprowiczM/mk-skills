#!/usr/bin/env bash
# Pre-publish checks: marketplace validation, plugin validation, mod tests,
# and skills <-> marketplace entries (a skill may instead be covered by a mod of
# the same name). Run from anywhere.
set -euo pipefail

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST=.claude-plugin/marketplace.json
fail=0

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo "Usage: scripts/check.sh   (validates marketplace and plugins, tests mods, matches skills to entries)"; exit 0
fi
command -v claude >/dev/null 2>&1 || { echo "error: claude CLI not found" >&2; exit 1; }

echo "== marketplace"
claude plugin validate . --strict

echo "== plugin dirs"
for d in plugins/*/; do
  [ -f "$d.claude-plugin/plugin.json" ] || continue
  echo "-- $d"
  claude plugin validate "$d" --strict
done

echo "== mod tests"
for d in plugins/*/; do
  [ -d "$d/hooks" ] || continue
  echo "-- $d"
  (cd "$d" && claude plugin test .)
done

echo "== skill frontmatter"
# Strict YAML: some harnesses drop a skill whose frontmatter does not parse
# (an unquoted ": " in a description is the usual cause).
if python3 -c 'import yaml' 2>/dev/null; then PY=(python3)
elif command -v uv >/dev/null 2>&1; then PY=(uv run --quiet --no-project --with pyyaml python3)
else echo "error: need PyYAML (or uv) to check the frontmatter" >&2; exit 1; fi
"${PY[@]}" - <<'PYEOF'
import glob, os, re, sys, yaml
bad = 0
for path in sorted(glob.glob("skills/*/SKILL.md") + glob.glob("skills/*/helpers/*/*.md")):
    text = open(path, encoding="utf-8").read()
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    want = os.path.basename(os.path.dirname(path)) if path.endswith("SKILL.md") else os.path.basename(path)[:-3]
    try:
        meta = yaml.safe_load(m.group(1)) if m else None
    except yaml.YAMLError as err:
        print(f"{path}: invalid YAML: {err}"); bad = 1; continue
    if not isinstance(meta, dict) or meta.get("name") != want:
        print(f"{path}: name must be {want!r}"); bad = 1; continue
    size = len(str(meta.get("description") or ""))
    if not 0 < size <= 1024:
        print(f"{path}: description has {size} characters (allowed 1 to 1024)"); bad = 1
    # every file a skill names in backticks must exist
    if path.endswith("SKILL.md"):
        root = os.path.dirname(path)
        for ref in set(re.findall(r"`((?:harness|scripts|helpers)/[\w./-]+|[\w-]+\.(?:md|toml))`", text)):
            if ref not in ("SKILL.md", "AGENTS.md", "CLAUDE.md", "GEMINI.md") and not os.path.exists(os.path.join(root, ref)):
                print(f"{path}: names a missing file {ref}"); bad = 1
sys.exit(bad)
PYEOF

echo "== skills <-> marketplace entries"
if command -v jq >/dev/null 2>&1; then
  entries="$(jq -r '.plugins[] | select((.skills // []) | length > 0) | .skills[] | sub("^\\./skills/";"")' "$MANIFEST" | sort)"
  names="$(jq -r '.plugins[] | select((.skills // []) | length > 0) | .name' "$MANIFEST" | sort)"
  mods="$(jq -r '.plugins[] | select((.skills // []) | length == 0) | .name' "$MANIFEST" | sort)"
else
  entries="$(python3 -c 'import json; [print(s[len("./skills/"):]) for p in json.load(open(".claude-plugin/marketplace.json"))["plugins"] for s in p.get("skills",[])]' | sort)"
  names="$(python3 -c 'import json; [print(p["name"]) for p in json.load(open(".claude-plugin/marketplace.json"))["plugins"] if p.get("skills")]' | sort)"
  mods="$(python3 -c 'import json; [print(p["name"]) for p in json.load(open(".claude-plugin/marketplace.json"))["plugins"] if not p.get("skills")]' | sort)"
fi
dirs="$(for d in skills/*/; do if [ -f "$d/SKILL.md" ]; then basename "$d"; fi; done | sort)"
# A skill with the name of a plugin without skills is covered by that mod.
covered="$(comm -12 <(echo "$dirs") <(echo "$mods"))"
dirs="$(comm -23 <(echo "$dirs") <(echo "$mods"))"
if [ "$dirs" != "$entries" ]; then
  echo "MISMATCH: skills/ dirs vs marketplace skills entries" >&2
  diff <(echo "$dirs") <(echo "$entries") >&2 || true; fail=1
fi
if [ "$dirs" != "$names" ]; then
  echo "MISMATCH: skill plugin names must equal the skill dir names" >&2; fail=1
fi
[ "$fail" -eq 0 ] || exit 1
echo "ok: skill folders matching a marketplace entry: $(echo "$dirs" | wc -l | tr -d ' ')"
[ -z "$covered" ] || echo "ok: covered by a mod of the same name, no skill entry: $(echo $covered)"
echo "ALL CHECKS PASSED"
