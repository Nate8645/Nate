#!/usr/bin/env bash
set -euo pipefail

export PATH="/home/user/.local/bin:$PATH"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "============================================================"
echo "  STEAL & SURVIVE 2027 — Full Local Verification Pipeline"
echo "============================================================"

echo "[1/7] Formatting check (StyLua)..."
if command -v stylua >/dev/null 2>&1; then
  stylua --check src/ tests/ --glob '!src/server/Vendor/**' --glob '!src/shared/Vendor/**'
  echo "  PASS: StyLua formatting clean."
else
  echo "  SKIP: stylua not installed."
fi

echo "[2/7] Luau bytecode compilation check (all .luau files)..."
compiled=0
while IFS= read -r -d '' f; do
  luau-compile --binary "$f" > /dev/null
  compiled=$((compiled + 1))
done < <(find src tests scripts -name '*.luau' -print0)
echo "  PASS: Compiled $compiled Luau files with 0 syntax errors."

echo "[3/7] Static type-check on pure standalone Luau modules (luau-analyze --mode=strict)..."
luau-analyze --mode=strict \
  src/shared/Constants.luau \
  src/shared/Types.luau \
  src/shared/Util/MathUtil.luau \
  src/shared/Config/Upgrades.luau \
  src/shared/Config/Events.luau \
  src/shared/Config/Monetization.luau \
  src/shared/Config/AudioConfig.luau \
  src/shared/Config/MeshAssetCatalog.luau \
  src/shared/Config/Quests.luau \
  src/shared/Config/Seasons.luau \
  src/shared/Config/TutorialData.luau \
  src/shared/Config/ArtPalette.luau \
  src/shared/Config/CosmeticsCatalog.luau \
  src/shared/Config/GrowthExperiments.luau \
  src/shared/Config/RetentionGoals.luau
echo "  PASS: 15 pure strict modules passed luau-analyze (0 TypeErrors)."

echo "[4/7] Static security & anti-pattern audit..."
python3 scripts/static-security-audit.py

echo "[5/7] Executing real Luau 0.748 VM unit & integration tests..."
python3 scripts/run-luau-tests.py

echo "[6/7] Building & validating Roblox Studio XML place (.rbxlx)..."
python3 scripts/build-rbxlx.py

echo "[7/7] Packaged .rbxlx XML forensic security audit + offline simulators..."
python3 scripts/static-security-audit.py --audit-rbxlx
python3 scripts/simulate-economy.py > /dev/null
python3 scripts/simulate-scale.py > /dev/null
python3 scripts/simulate-revenue.py > /dev/null
python3 scripts/export-localization-csv.py --check > /dev/null
python3 scripts/marketing-ops.py --validate > /dev/null
python3 scripts/studio-ops.py --validate > /dev/null
echo "  PASS: Packaged XML clean; economy, scale, revenue sims, 13-lang CSV, marketing-ops & studio-ops PASSED."

echo "============================================================"
echo "  ALL LOCAL VERIFICATION GATES PASSED!"
echo "  Reminder: Real Roblox Studio interactive playtest still"
echo "  required on Windows/macOS before publishing live."
echo "============================================================"
