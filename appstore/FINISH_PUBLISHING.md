# Finish publishing Mirror Drop: Terminal commands

Run these on your Mac, one at a time, in Terminal. Each downloads the newest version of the
script from this branch and asks for anything it needs (the first time only).

Before you start, have your App Store Connect API key file (`AuthKey_XXXX.p8`) in **Downloads**
(App Store Connect → Users and Access → Integrations → App Store Connect API → Team Keys → +).

## Everything at once

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/publish-all.sh | bash
```

It runs steps 1, 3, 4, a review-screenshot fix for the purchases, and 6 below, in order, and waits while Apple processes
the build. If a step stops, fix what it says and paste the same line again: finished steps are skipped. Before it, publish
App Privacy once on the website (App Store Connect → the app → App Privacy → "No, we do not collect data" → Publish).

## 1. Put the newest game into your Xcode project

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/update-mac.sh | bash
```

Tester versions on your own iPhone (they never touch the real game's purchases):

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/update-mac.sh | MD_VARIANT=all bash
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/update-mac.sh | MD_VARIANT=free bash
```

`all` owns every pack and VIP, has 99,999 Mirror Shards, and adds a Tester panel in the profile
that starts a run with any event. `free` is the free version with everything locked.
Run the first command again (without MD_VARIANT) to go back to the real game before uploading.

## 2. Create the in-app purchases

The one-time packs are created by the repository's IAP workflow from `appstore/products.json`.
**VIP** (`mirrordrop.vip.monthly`) is created by hand: follow `appstore/VIP_SETUP.md`.

## 3. Upload the build

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/upload-app.sh | bash
```

It also writes your app's App Store link into the share card (so the card's link and QR code work) and adds the
Photos permission sentence that **Save Image** in the share sheet needs.

## 4. Fill in the App Store page (text, links, age rating, the 10 new screenshots)

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/fill-app.sh | bash
```

## 5. Answer the Content Rights question

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/rights-app.sh | bash
```

## 6. Submit for review

Before this step, every purchase must be **Ready to Submit** in App Store Connect (price, display name, description
and review screenshot): the packs, the five continue packs and VIP. The script puts the newest build on 1.0 and sends
the app, the packs, the continues and VIP to review together (Apple only reviews first purchases alongside an app
version). If anything isn't ready, it stops, lists it, and submits nothing.

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/submit-app.sh | bash
```

## 7. Check on the review any time

```
curl -fsSL https://raw.githubusercontent.com/gabtobflores-lab/ducky-run/claude/ducky-run-game/status-app.sh | bash
```

It says in plain words where the app and each purchase are: waiting for review, in review, approved, live, or what Apple
needs. Apple also emails you at every step, and the App Store Connect app on your iPhone shows the same status.
Version 1.0 is set to go live automatically the moment it's approved.

## Things only you can do in App Store Connect

- Accept the **Paid Apps agreement** and add bank and tax details (Business section).
- **App Privacy**: answer "Data Not Collected".
- **Game Center**: turn it on and attach the leaderboards (listed in `appstore/APP_STORE.md`),
  including `mirrordrop.daily`.
- Add VIP (step 2) to the version before submitting, or submit without it and add it in an update.
