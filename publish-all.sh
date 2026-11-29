#!/bin/bash
# Publishes Mirror Drop in one go: the newest game into your Xcode project, the app built and uploaded, the App Store
# page filled in, review screenshots on the in-app purchases, then the app and every purchase submitted for review
# (it waits while Apple processes the build). Paste into Terminal:
#   curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/publish-all.sh | bash
# If a step stops, fix what it says and run the same line again: finished steps are skipped (the app is never uploaded twice).
set -uo pipefail
BRANCH="https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game"
SHA=$(curl -fsSL -H "Accept: application/vnd.github.sha" "https://api.github.com/repos/gabtobflores-lab/ducky-run/commits/claude/ducky-run-game" 2>/dev/null)
[[ "$SHA" =~ ^[0-9a-f]{40}$ ]] || { echo "Couldn't reach GitHub. Check your internet and try again."; exit 1; }
BASE="https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/$SHA"
CFG="$HOME/.mirrordrop"; mkdir -p "$CFG"; DONE="$CFG/published-${SHA:0:12}"; touch "$DONE"
ls "$HOME"/Downloads/AuthKey_*.p8 "$HOME"/Desktop/AuthKey_*.p8 >/dev/null 2>&1 || { echo "Put your App Store Connect API key file (AuthKey_….p8) in Downloads first, then run this again."; exit 1; }

step() { # $1 number, $2 what it does, $3 script
  echo; echo "━━━━━━━━ Step $1 of 5: $2 ━━━━━━━━"
  if grep -qx "$1" "$DONE"; then echo "✓ already done for this version: skipped"; return; fi
  if curl -fsSL "$BASE/$3" | bash; then echo "$1" >> "$DONE"; echo "✓ step $1 done"
  else
    echo; echo "✗ Stopped at step $1: $2."
    echo "  Fix what it says just above, then paste the same line again. Steps already done are skipped."
    exit 1
  fi
}

echo "Publishing Mirror Drop (about 30 to 60 minutes, mostly Apple processing the build)."
echo "It asks for anything it needs the first time only. App Privacy must be published on the website (see the guide)."
step 1 "put the newest game into your Xcode project" update-mac.sh
step 2 "build the app and upload it to Apple" upload-app.sh
step 3 "fill in the App Store page (text, links, screenshots, review notes)" fill-app.sh
step 4 "add review screenshots to the in-app purchases" fix-screenshots.sh
step 5 "submit the app and every in-app purchase for review" submit-app.sh
echo; echo "━━━━━━━━ Where it stands now ━━━━━━━━"
curl -fsSL "$BASE/status-app.sh" | bash
echo
echo "✅ Submitted. Apple usually reviews within 1 to 2 days, emails you at each step, and Mirror Drop goes live by itself once approved."
echo "Check on it any time with:"
echo "  curl -fsSL $BRANCH/status-app.sh | bash"
