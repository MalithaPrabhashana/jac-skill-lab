# Pinned settings, sourced by every lab script. Every result records them, so change them on purpose.
# Override per run with env vars, e.g. JAC_VERSION=0.40.0 MODEL=haiku lab/run_plan.sh ...

LAB="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

JAC_VERSION="${JAC_VERSION:-0.39.2}"
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64)  JAC_PLATFORM=macos-aarch64 ;;
  Linux-x86_64)  JAC_PLATFORM=linux-x86_64 ;;
  Linux-aarch64) JAC_PLATFORM=linux-aarch64 ;;
  *) echo "unsupported platform $(uname -s)-$(uname -m)" >&2; return 1 2>/dev/null || exit 1 ;;
esac
JAC_SRC="$LAB/bin/jac-$JAC_VERSION-$JAC_PLATFORM"   # fetched by lab/get_jac.sh, sha256-checked

# Students work outside the repo (and outside any folder with a .claude/ or CLAUDE.md),
# so nothing personal or from the lab leaks into their context. Real path, because
# permission rules match the resolved path (/tmp is /private/tmp on macOS).
mkdir -p /tmp/jac-skill-lab
TMP_ROOT="$(cd /tmp/jac-skill-lab && pwd -P)"
JAC_DIR="$TMP_ROOT/bin/$JAC_VERSION"   # students see jac here, so PATH does not lead them to the lab
JAC_BIN="$JAC_DIR/jac"
RUNS_ROOT="$TMP_ROOT/runs"

MODEL="${MODEL:-sonnet}"                    # Claude Code alias; the resolved id is recorded per run
AGENT_TIMEOUT="${AGENT_TIMEOUT:-900}"       # seconds per student run; a timeout is a fail
GRADE_TIMEOUT="${GRADE_TIMEOUT:-120}"       # seconds per grading step; catches walkers that never stop
PARALLEL="${PARALLEL:-3}"                   # student runs at once; drop to 2 on rate limits
BUDGET_USD="${BUDGET_USD:-}"                # optional cap on student spend per experiment; run_one.sh refuses past it
