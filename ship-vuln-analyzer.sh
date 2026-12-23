#!/usr/bin/env bash
# ============================================================
#  ShipPaulJobs  Ship Vulnerability Analyzer  (macOS / Linux)       version 0.1
# ------------------------------------------------------------
#  A thin wrapper. It does NOT reimplement scanning: it runs
#  mature open-source supply-chain tools over software you own
#  and collects their output into one timestamped folder plus
#  a small HTML index.
#
#    syft        -> SBOM (CycloneDX)
#    trivy       -> vulnerabilities, misconfiguration, secrets
#    osv-scanner -> dependency vulnerabilities (OSV database)
#    trufflehog  -> verified secrets (optional)
#
#  This is the "analyse" step that follows Ship Asset Scanner
#  (the "identify" step). Point --target at a repository, an
#  unpacked supplier package, or an extracted firmware image.
#
#  ONLY scan code, images or systems you own or are authorised
#  to assess. The tools above fetch vulnerability data over the
#  network; they do not scan other hosts.
# ============================================================
set -u

VERSION="0.1"
TARGET="."
OUT="$HOME/Desktop/ship-vuln-analyzer"
OPEN=1

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="${2:-}"; shift 2 ;;
    --out)    OUT="${2:-}";    shift 2 ;;
    --no-open) OPEN=0;         shift ;;
    -h|--help)
      echo "ShipPaulJobs Ship Vulnerability Analyzer $VERSION"
      echo "Usage: bash ship-vuln-analyzer.sh [--target DIR] [--out DIR] [--no-open]"
      echo "  --target DIR   what to scan (default: current directory)"
      echo "  --out DIR      where to write the report (default: ~/Desktop/ship-vuln-analyzer)"
      echo "  --no-open      do not open the report when finished"
      exit 0 ;;
    *) echo "Unknown option: $1  (try --help)"; exit 1 ;;
  esac
done

have(){ command -v "$1" >/dev/null 2>&1; }

if [ ! -e "$TARGET" ]; then
  echo "Target not found: $TARGET"
  exit 1
fi

TS="$(date +%Y%m%d-%H%M%S)"
DEST="$OUT/$TS"
mkdir -p "$DEST"

echo "ShipPaulJobs Ship Vulnerability Analyzer $VERSION"
echo "Target : $TARGET"
echo "Output : $DEST"
echo

PRODUCED=""
note(){ PRODUCED="$PRODUCED$1
"; }

run_syft(){
  if ! have syft; then echo "- syft        not installed (skip)  https://github.com/anchore/syft"; return; fi
  echo "- syft        generating SBOM (CycloneDX)..."
  if syft "dir:$TARGET" -o "cyclonedx-json=$DEST/sbom.cdx.json" >/dev/null 2>&1; then
    echo "              -> sbom.cdx.json"; note "sbom.cdx.json|Software bill of materials (CycloneDX)|syft"
  else echo "              !! syft failed"; fi
}

run_trivy(){
  if ! have trivy; then echo "- trivy       not installed (skip)  https://github.com/aquasecurity/trivy"; return; fi
  echo "- trivy       filesystem scan (vuln + misconfig + secret)..."
  if trivy fs --scanners vuln,misconfig,secret --format json --output "$DEST/trivy.json" "$TARGET" >/dev/null 2>&1; then
    echo "              -> trivy.json"; note "trivy.json|Vulnerabilities, misconfigurations, secrets|trivy"
  else echo "              !! trivy failed"; fi
}

run_osv(){
  if ! have osv-scanner; then echo "- osv-scanner not installed (skip)  https://github.com/google/osv-scanner"; return; fi
  echo "- osv-scanner dependency vulnerabilities..."
  # osv-scanner exits non-zero when it finds vulnerabilities; that is not an error here.
  osv-scanner --format json --output "$DEST/osv.json" -r "$TARGET" >/dev/null 2>&1 || true
  if [ -s "$DEST/osv.json" ]; then
    echo "              -> osv.json"; note "osv.json|Dependency vulnerabilities (OSV)|osv-scanner"
  else echo "              (no output)"; fi
}

run_trufflehog(){
  if ! have trufflehog; then echo "- trufflehog  not installed (skip, optional)  https://github.com/trufflesecurity/trufflehog"; return; fi
  echo "- trufflehog  verified secrets..."
  trufflehog filesystem "$TARGET" --json > "$DEST/secrets.ndjson" 2>/dev/null || true
  if [ -s "$DEST/secrets.ndjson" ]; then
    echo "              -> secrets.ndjson"; note "secrets.ndjson|Verified secrets (one JSON object per line)|trufflehog"
  else echo "              (none found)"; fi
}

run_syft
run_trivy
run_osv
run_trufflehog

# ---- minimal HTML index (develop this to taste) ----
INDEX="$DEST/index.html"
{
  echo "<!doctype html><meta charset=utf-8>"
  echo "<title>Ship Vulnerability Analyzer report</title>"
  echo "<style>body{font:15px/1.6 -apple-system,Segoe UI,Arial,sans-serif;max-width:820px;margin:40px auto;padding:0 16px;color:#17324e}"
  echo "h1{font-size:20px}code{background:#eef3f8;padding:1px 5px;border-radius:4px}"
  echo "table{border-collapse:collapse;width:100%;margin-top:14px}td,th{border:1px solid #d7e2ee;padding:8px 10px;text-align:left}"
  echo "th{background:#0a2342;color:#fff;font-size:13px}.muted{color:#5a7a99;font-size:13px}</style>"
  echo "<h1>ShipPaulJobs &middot; Ship Vulnerability Analyzer</h1>"
  echo "<p class=muted>Target: <code>$TARGET</code> &middot; $TS</p>"
  echo "<table><tr><th>File</th><th>What it is</th><th>Tool</th></tr>"
  if [ -n "$PRODUCED" ]; then
    printf '%s' "$PRODUCED" | while IFS='|' read -r f d t; do
      [ -z "$f" ] && continue
      echo "<tr><td><a href=\"./$f\">$f</a></td><td>$d</td><td><code>$t</code></td></tr>"
    done
  else
    echo "<tr><td colspan=3 class=muted>No scanners were available. Install syft / trivy / osv-scanner and re-run.</td></tr>"
  fi
  echo "</table>"
  echo "<p class=muted>Raw tool output above. Review every finding in context; a finding is not a confirmed exploit.</p>"
} > "$INDEX"

echo
echo "Report: $INDEX"
if [ "$OPEN" = "1" ]; then
  if have open; then open "$INDEX" >/dev/null 2>&1 || true
  elif have xdg-open; then xdg-open "$INDEX" >/dev/null 2>&1 || true; fi
fi
