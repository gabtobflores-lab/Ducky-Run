#!/bin/bash
# Lets your own Apple ID install Mirror Drop on your iPhone with TestFlight, so you can play every new build and
# try every purchase for free before (and after) it's on the App Store. Paste into Terminal:
#   curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/testflight-app.sh | bash
set -uo pipefail
BASE="https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game"
CFG="$HOME/.mirrordrop"; mkdir -p "$CFG"
P8=$(ls -t "$HOME"/Downloads/AuthKey_*.p8 "$HOME"/Desktop/AuthKey_*.p8 2>/dev/null | head -1)
[ -n "$P8" ] || { echo "I can't find your API key file (AuthKey_….p8) in Downloads."; exit 1; }
KEY_ID=$(basename "$P8" .p8); KEY_ID=${KEY_ID#AuthKey_}
ISSUER=$(cat "$CFG/issuer" 2>/dev/null)
until [[ "$ISSUER" =~ ^[0-9a-fA-F-]{36}$ ]]; do echo "Paste the Issuer ID (App Store Connect → Users and Access → Integrations), then press Return:"; read -r ISSUER < /dev/tty; ISSUER=$(echo "$ISSUER" | tr -d '[:space:]'); done
echo "$ISSUER" > "$CFG/issuer"
TESTER=$(cat "$CFG/tester" 2>/dev/null)
until [[ "$TESTER" == *@*.* ]]; do echo "The Apple ID email you use on your iPhone (for TestFlight), then press Return:"; read -r TESTER < /dev/tty; TESTER=$(echo "$TESTER" | tr -d '[:space:]'); done
echo "$TESTER" > "$CFG/tester"
W=$(mktemp -d); curl -fsSL "$BASE/tools/fix_iap_screenshots.swift" -o "$W/asc.swift" || { echo "Download failed."; exit 1; }
echo "Setting up TestFlight…"; echo
MODE=testflight TESTER="$TESTER" BUNDLE=com.claudineaguilera.mirrordrop KEY_ID="$KEY_ID" ISSUER_ID="$ISSUER" P8="$P8" SHOTS="" swift "$W/asc.swift" 2>/dev/null
