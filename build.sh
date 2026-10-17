#!/usr/bin/env bash
# Build dist/aidom.dat from v2fly/domain-list-community + extras.txt
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${AIDOM_WORK_DIR:-/tmp/aidom-dat-build}"
DLC_DIR="${WORK}/domain-list-community"
OUT_DAT="${ROOT_DIR}/dist/aidom.dat"
DATA_DIR="${WORK}/data"
EXTRAS_FILE="${ROOT_DIR}/extras.txt"

mkdir -p "${WORK}" "${ROOT_DIR}/dist"
if [[ ! -d "${DLC_DIR}/.git" ]]; then
  git clone --depth 1 https://github.com/v2fly/domain-list-community.git "${DLC_DIR}"
elif [[ ! -f "${DLC_DIR}/internal/dlc/dlc.go" ]]; then
  rm -rf "${DLC_DIR}"
  git clone --depth 1 https://github.com/v2fly/domain-list-community.git "${DLC_DIR}"
else
  git -C "${DLC_DIR}" pull --ff-only || true
fi

rm -rf "${DATA_DIR}"
mkdir -p "${DATA_DIR}"

python3 - <<'PY' "${DLC_DIR}/data" "${DATA_DIR}" "${EXTRAS_FILE}"
import sys
from pathlib import Path

dlc = Path(sys.argv[1])
out = Path(sys.argv[2])
extras_path = Path(sys.argv[3])

def load_list(name, seen=None, depth=0):
    if seen is None:
        seen = set()
    if name in seen or depth > 30:
        return []
    seen.add(name)
    p = dlc / name
    if not p.exists():
        return []
    rows = []
    for line in p.read_text(errors="ignore").splitlines():
        line = line.split("#")[0].strip()
        if not line:
            continue
        if line.startswith("include:"):
            inc = line.split()[0][len("include:"):]
            rows.extend(load_list(inc, seen, depth + 1))
            continue
        rows.append(line.split()[0])
    return rows

extras = extras_path.read_text(errors="ignore")

tags = {
    "openai": load_list("openai"),
    "anthropic": load_list("anthropic"),
    "cursor": load_list("cursor"),
    "xai": load_list("xai"),
    "perplexity": load_list("perplexity"),
    "deepseek": load_list("deepseek"),
    "elevenlabs": load_list("elevenlabs"),
    "github-copilot": load_list("github-copilot"),
    "jetbrains-ai": load_list("jetbrains-ai"),
    "google-deepmind": load_list("google-deepmind"),
    "meta-ai": ["domain:meta.ai", "domain:llama.com", "domain:metaaivm.com", "domain:muse.ai"],
    "category-ai-chat": load_list("category-ai-!cn"),
}

combined = []
seen = set()
for row in load_list("category-ai-!cn"):
    key = row.lower()
    if key not in seen:
        seen.add(key)
        combined.append(row)
for line in extras.splitlines():
    line = line.split("#")[0].strip()
    if not line:
        continue
    key = line.lower()
    if key not in seen:
        seen.add(key)
        combined.append(line)
tags["ai"] = combined

for tag, rows in tags.items():
    body = "\n".join(rows) + "\n"
    (out / tag).write_text(body)
    print(f"wrote {tag}: {len(rows)} rules")
PY

mkdir -p "${WORK}/out"
(
  cd "${DLC_DIR}"
  go run ./ \
    -datapath="${DATA_DIR}" \
    -outputdir="${WORK}/out" \
    -outputname=aidom.dat
)

cp -f "${WORK}/out/aidom.dat" "${OUT_DAT}"
sha256sum "${OUT_DAT}" | tee "${OUT_DAT}.sha256"
ls -la "${OUT_DAT}"
echo "OK: ${OUT_DAT}"
