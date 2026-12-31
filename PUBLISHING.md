# Publishing Mirror Drop

Everything you need is in the **`release/`** folder. It is the finished game as a web app: it installs to the iPhone home screen with its own icon, opens full screen like a native app, and keeps working offline once it has been opened.

**No internet needed.** The game never goes online: every image, effect and line of code is inside `index.html`. Once someone has opened your link a single time (or added it to their home screen), it opens and plays with no connection at all, even in aeroplane mode. The App Store version from Option 2 is offline from the start.

| File | What it is |
|---|---|
| `index.html` | The game |
| `manifest.webmanifest` | App name, icon and colours used when someone installs it |
| `sw.js` | Offline support |
| `apple-touch-icon.png`, `icon-192.png`, `icon-512.png` | Home-screen icons |
| `app-store-icon-1024.png` | The 1024×1024 icon App Store Connect asks for |

## Option 1: put it on the web (5 minutes, free)

1. Download the `release` folder from this repository.
2. Go to **app.netlify.com/drop** and drag the `release` folder onto the page.
3. Netlify gives you a link such as `https://mirror-drop-123.netlify.app`. You can rename it in Netlify's site settings.
4. On an iPhone, open the link in Safari, tap **Share → Add to Home Screen**. Mirror Drop now sits on the home screen with its icon and opens full screen.

Cloudflare Pages, Vercel and GitHub Pages work the same way: upload the contents of `release/`. The site must be served over `https://` for offline support to switch on; all of these do that automatically.

## Option 2: the App Store ($0.99)

The iOS project is already set up in `ios/`: iPhone only, portrait only, full screen, your icon and launch screen, and the encryption question answered. You need a Mac with Xcode, Node.js (nodejs.org), and an Apple Developer Program membership ($99 a year).

1. **One-time setup in App Store Connect** (appstoreconnect.apple.com): under *Business*, accept the **Paid Apps agreement** and add your bank and tax details. Apple won't sell a $0.99 app until this is done.
2. **Pick your app ID.** Open `capacitor.config.json` and change `com.yourname.mirrordrop` to something unique to you: replace `yourname` with your own name or studio name.
3. **Open the project.** In Terminal, in this repository's folder:
   ```
   npm install
   npm run ios
   ```
   Xcode opens with the app.
4. **Sign it.** In Xcode, click *App* in the left sidebar → *Signing & Capabilities* → choose your Team, and set *Bundle Identifier* to the same ID as step 2.
5. **Try it on your iPhone.** Plug it in, pick it at the top of Xcode, press ▶. Turn on airplane mode and play: it works fully offline.
6. **Upload.** Choose *Any iOS Device* at the top, then *Product → Archive* → *Distribute App* → *App Store Connect*.
7. **Create the listing.** In App Store Connect, make a new app with the same bundle ID, then copy everything from [`appstore/APP_STORE.md`](appstore/APP_STORE.md): name, subtitle, description, keywords, price ($0.99), category, age rating and privacy answers. Upload the eight images from `appstore/screenshots/`.
8. **Game Center.** In Xcode, *Signing & Capabilities* should already list Game Center (the project includes it). In App Store Connect, switch on Game Center for the app and create the 12 leaderboards listed in [`appstore/APP_STORE.md`](appstore/APP_STORE.md), then attach them to the version you submit. To test before release, sign in to a Game Center sandbox account on your iPhone (Settings → Game Center).
9. **Privacy and support links.** Apple needs both. Put your email into `release/privacy.html`, upload the `release` folder (Option 1), and use `https://your-site/privacy.html` for both.
10. **Submit for review.** Reviews usually take one to two days.

## Option 3: the App Store with plain Swift code (no npm, works on iPad)

Apple needs a real app, not an HTML page. [`swift-app/MirrorDropApp.swift`](swift-app/MirrorDropApp.swift) is that app in one Swift file. It shows the game full screen and provides saving and Game Center itself, so you only need two files: that Swift file and `release/index.html`.

**Easiest: the ready-made Xcode project (Mac).** Run `bash tools/build-xcode-zip.sh` (or use the zip you were sent). It makes `Mirror Drop Xcode.zip` with the project, the game, the icon and every iPhone setting already inside.
1. Unzip it and double-click `MirrorDrop.xcodeproj`.
2. Click *MirrorDrop* at the top of the left sidebar → *Signing & Capabilities* → choose your **Team**, and change the Bundle Identifier from `com.yourname.mirrordrop` to your own.
3. Plug in your iPhone, pick it at the top, and press ▶. To publish, use *Product → Archive* as in Option 2, step 6.

**Swift Playgrounds (iPad or Mac):**
1. Make a new **App** project.
2. Open `MyApp.swift`, select everything, and paste in the whole of `MirrorDropApp.swift`. Delete `ContentView.swift`.
3. Add the game: use the **+** button in the sidebar to insert a file, and pick `index.html` from the `release` folder. Keep the name `index.html`.
4. In **App Settings**: set the name, the icon (`release/app-store-icon-1024.png`), portrait orientation, and your bundle ID. Add **Game Center** under Capabilities if it is offered. If it is not, the game still works; only the world leaderboards stay off.
5. Press ▶ to try it, then use **Upload to App Store Connect** in App Settings.

**Xcode (Mac):**
If your project was made with the **Storyboard** interface (it has `AppDelegate.swift`, `SceneDelegate.swift` and `ViewController.swift`), use [`swift-app/ViewController.swift`](swift-app/ViewController.swift) instead: replace everything in `ViewController.swift` with it, do not add `MirrorDropApp.swift`, then do step 3 onwards. For a **SwiftUI** project:

1. *File → New → Project → iOS → App*, interface **SwiftUI**.
2. Replace everything in the `…App.swift` file with `MirrorDropApp.swift`, and delete `ContentView.swift`.
3. Drag `release/index.html` into the project, ticking *Copy items if needed* and your app target. To check it is in the app: click the project → your target → *Build Phases* → *Copy Bundle Resources*, and `index.html` must be listed there (about 10 MB). That file is the whole game; the Swift file only opens it.
4. *Signing & Capabilities → + Capability → Game Center*. Under *General*, set iPhone only and Portrait only.
5. Archive and upload as in Option 2, step 6.

Then create the listing and leaderboards in App Store Connect as in Option 2, steps 7 to 10.

## After you change the game

The game's source is `mirror.html`. After editing it, run

```
bash tools/build-release.sh
```

to rebuild `release/`, then upload the folder again. For the App Store, run `npm run ios`, raise the *Build* number in Xcode (*App → General*), and archive again. Every build gets a new version number, so players get the update the next time they open the game.

## Pricing plan (agreed, to build once the Apple Developer account exists)

Free download, four one-time purchases on one screen (design preview: appstore/unlock.html). Max is highlighted "Best value" and pre-selected.

| Tier | Price | Role | Unlocks |
|---|---|---|---|
| Free | $0 | hook | Easy, Normal and Hard, 20 of the 28 events: everything from the real world, the Daily Challenge, Play together, Game Center, share cards |
| Plus | $0.99 | real but looks small | Chill and Zen mode, plus one of the seven big events: Aqua |
| Pro | $1.79 | decoy | Everything in Plus, and a second one: Black Hole |
| Max | $1.99 | main pick | Everything: Chill, Zen, Insane, Impossible, Infinite, all seven big events (Aqua, Black Hole, Supernova, Crown, Skybound, Alien Invasion and the secret one, never named in the shop or the App Store), two continues a run, card colours and rings |
| Supporter | $4.99 | for fans | All of Max, plus the Golden Run, a gold app icon, gold share cards, and the Supporter ring and badge (Founding Supporter in the launch year) |

VIP ($3.99 a month, separate from the packs): 1.5× Mirror Shards, the Dreamlit event (only VIP has it), one free continue in each day's Daily Challenge, two free continues a week and up to three a run, a weekly preview of a rare event, and the VIP icon, card and badge.

Golden Run (Supporter): the moment the score passes the old best there is a soft white flash and a ring of light with sparks around each ball; both balls turn to liquid gold (moving reflection, bright rim, twinkling glints, warm halo) and leave a trail of gold dust; the score turns gold, a 'Golden Run · New best' tag appears, and a warm chime and success haptic play.
Upgrades cost only the difference (for example Pro → Max $0.20, Max → Supporter $3.00).
The offer appears only when tapping a locked difficulty, after the free daily Hard run, and once after a new best on Normal.
No fake timers or fake "was" prices. No ads; the game stays fully offline. Locked difficulties stay visible on the slider with a lock.
Supporter settings (profile, Supporters only): switches for Golden Run, Supporter ring, Supporter badge and gold share cards, plus an App Icon picker (Classic / Gold, via iOS alternate app icons). Turning them off changes only the look; the purchase stays.

### In-app purchases to create in App Store Connect (all Non-Consumable)

| Product ID | Price | Gives |
|---|---|---|
| mirrordrop.plus | $0.99 | Plus |
| mirrordrop.pro | $1.79 | Pro |
| mirrordrop.max | $1.99 | Max |
| mirrordrop.supporter | $4.99 | Supporter |
| mirrordrop.upgrade.pro.from.plus | $0.79 | Plus → Pro |
| mirrordrop.upgrade.max.from.plus | $0.99 | Plus → Max |
| mirrordrop.upgrade.max.from.pro | $0.29 | Pro → Max (Apple's lowest price; the true difference is $0.20) |
| mirrordrop.upgrade.supporter.from.plus | $3.99 | Plus → Supporter |
| mirrordrop.upgrade.supporter.from.pro | $3.29 | Pro → Supporter |
| mirrordrop.upgrade.supporter.from.max | $2.99 | Max → Supporter |

The app reads the real prices from the App Store, so changing a price there needs no app update.
Game Center: add one more leaderboard, `mirrordrop.daily` (Daily Challenge, high score).
Founding Supporter: `Store.foundingUntil` in MirrorDropApp.swift, set it to one year after launch.
Family Sharing: turn it on for each pack in App Store Connect (the purchase screen says it is included).

## Before the next update goes live

- **Privacy policy on the website.** The policy inside the game (`mirror.html`) already mentions recordings of best runs; `site/privacy.html` doesn't yet, because any push that changes `site/` puts it online at once. Copy the wording of "What stays on your iPhone" and "Player cards, world leaderboards and crews" across when the update is released.
- **Apple Watch.** The watch app is in `watch-app/` and `tools/add-watch.py` puts it inside an Xcode project, with the bundle ID of the iPhone app plus `.watchkitapp`. The TestFlight workflow does this by itself; `upload-app.sh` and the `.ipa` for Sideloadly don't yet, so they still make the iPhone and iPad app alone. An app with a watch app also needs Apple Watch screenshots in App Store Connect (`.github/workflows/watch-check.yml` takes them in the simulator).
- **Home Screen widgets.** They are in `widget-app/`, and `tools/add-widget.py` puts them inside an Xcode project with the iPhone app's bundle ID plus `.widget`. Your level and shards reach them through the App Group `group.` + the app's bundle ID (`group.com.gabtobflores.mirrordrop`): switch App Groups on for the App ID and choose that group, and do the same for the widget's App ID (Xcode does both when it signs automatically). The TestFlight workflow adds them; `upload-app.sh` and the `.ipa` for Sideloadly don't yet.
- **CloudKit.** Leaderboard replays need the record type `Run`: `k` (String, queryable), `score` (Int64, queryable and sortable), `pid`, `alias`, `name`, `av` (String), `at` (Int64), `data` (Bytes). Mirror Fractal needs `Gift`: `to` (String, queryable), `title` (String, queryable: it finds everyone who has it for the Remove list), `at` (Int64). Deploy the schema to Production with the rest.
