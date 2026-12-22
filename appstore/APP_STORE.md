# Mirror Drop: App Store listing

Copy each field into App Store Connect. Character counts are within Apple's limits.

## Basics

| Field | Value |
|---|---|
| App name (30 max) | **Mirror Drop** |
| Subtitle (30 max) | **Two balls. One tap. No Wi-Fi.** |
| Price | **$0.99** (paid up front, no in-app purchases, no ads) |
| Primary category | Games → **Arcade** |
| Secondary category | Games → **Casual** |
| Age rating | **4+** (answer "None" to every content question) |
| Privacy ("App Privacy" section) | **Data Collected** since player cards and crews (3.x): User ID (the Game Center player ID), Gameplay Content (scores, achievements, crew) and Name (display name), all **linked to the user**, **not used for tracking**, purpose **App Functionality** |
| Copyright | 2026 *your name* |

If "Mirror Drop" is already taken, use **Mirror Drop: Offline Arcade** (27 characters).

## Promotional text (170 max, can be changed any time without a new review)

> Two balls, one tap, eight living skies. Dodge falling blocks through storms, fog and the northern lights. No Wi-Fi, no ads, no tracking. Just play.

## Description (4000 max)

> **Two balls. One tap. Zero Wi-Fi needed.**
>
> Mirror Drop is a calm-looking, fast-playing arcade game you can take anywhere. Every tap moves both balls at once, mirrored across the screen. Squeeze them together, spread them apart, and thread them through the falling blocks. Grab gems to build your combo. Every ten seconds the world speeds up.
>
> **A sky that's alive**
> The weather changes while you play, and each event looks and feels different:
> • **Aurora**: shimmering northern lights drift and fold overhead
> • **Storm**: heavy clouds, rain on the glass, and lightning that can charge the blocks
> • **Meteor shower**: a violet night sky with a real moon and shooting stars
> • **Fog**: the screen clouds over, so keep your nerve
> • **Hail**: short and heavy
> • **Wind**: gusts push both balls off course
> • **Heat wave** and **sun flash**: shimmering air and blinding glare
>
> **Play anywhere**
> Mirror Drop never needs an internet connection. Play on a plane, on the subway, in the mountains or in airplane mode. No accounts, no ads, no tracking, no in-app purchases. Pay once and it's yours.
>
> **Your pace**
> • Six difficulty levels, from Chill to Impossible
> • Normal mode with a final stretch to finish, or Infinite mode for high-score runs
> • Two or three columns per side
> • A best score for every combination
> • Worldwide Game Center leaderboards for every difficulty, plus your own best runs
>
> **Made with care**
> Smooth, battery-friendly graphics tuned for iPhone, gentle animations that respect Reduce Motion, and a game that pauses itself the moment you leave.
>
> One tap to learn. One more run, every time.

## Keywords (100 max, comma-separated, no spaces)

```
offline,no wifi,arcade,reflex,dodge,one tap,casual,weather,aurora,storm,mirror,endless,airplane
```

## Game Center leaderboards

In App Store Connect, open your app → **Services → Game Center**, switch Game Center on, and create these 12 **Classic** leaderboards. For each one choose *Score format: Integer*, *Submission type: Best score*, *Sort: High to low*, *Score range: 0 to 1,000,000*, and add the English display name. The IDs must match exactly.

| Leaderboard ID | Display name |
|---|---|
| `mirrordrop.chill` | Chill |
| `mirrordrop.easy` | Easy |
| `mirrordrop.normal` | Normal |
| `mirrordrop.hard` | Hard |
| `mirrordrop.insane` | Insane |
| `mirrordrop.impossible` | Impossible |
| `mirrordrop.infinite.chill` | Chill · Infinite |
| `mirrordrop.infinite.easy` | Easy · Infinite |
| `mirrordrop.infinite.normal` | Normal · Infinite |
| `mirrordrop.infinite.hard` | Hard · Infinite |
| `mirrordrop.infinite.insane` | Insane · Infinite |
| `mirrordrop.infinite.impossible` | Impossible · Infinite |

Then add the leaderboards to the app version you submit (on the version page, under *Game Center*).

### 1.5: merged leaderboards (Normal, Extended Normal and Infinite together)

From 1.5 the game ranks every mode together on **one board per difficulty and column count**, so Normal runs no longer tie at 1,000.
Create these 12 more **Classic** leaderboards the same way (*Score format: Integer*, *Submission type: Best score*, *Sort: High to low*,
*Score range: 0 to 10,000,000*), add them to the version, and keep the earlier boards above: the game keeps sending to those too, and uses
them until it sees the new ones exist (it checks every time it loads world placings). A run's continues travel as the score's *context*,
and the game breaks ties with fewer continues.

| Leaderboard ID | Display name |
|---|---|
| `mirrordrop.chill.4col` | Chill · 4 columns |
| `mirrordrop.chill.6col` | Chill · 6 columns |
| `mirrordrop.easy.4col` | Easy · 4 columns |
| `mirrordrop.easy.6col` | Easy · 6 columns |
| `mirrordrop.normal.4col` | Normal · 4 columns |
| `mirrordrop.normal.6col` | Normal · 6 columns |
| `mirrordrop.hard.4col` | Hard · 4 columns |
| `mirrordrop.hard.6col` | Hard · 6 columns |
| `mirrordrop.insane.4col` | Insane · 4 columns |
| `mirrordrop.insane.6col` | Insane · 6 columns |
| `mirrordrop.impossible.4col` | Impossible · 4 columns |
| `mirrordrop.impossible.6col` | Impossible · 6 columns |

## Screenshots

Upload the eight images in `appstore/screenshots/`, in order, to the **6.9" iPhone** slot (1320 × 2868). App Store Connect scales them for smaller iPhones automatically.

1. Play under the northern lights
2. Two balls. One tap.
3. Ride out the storm
4. Make a wish
5. No Wi-Fi? No problem.
6. Keep your nerve
7. Chill to Impossible
8. Feel the wind

## App Review notes

> Mirror Drop is a single-player arcade game that runs entirely on the device. It needs no network connection or permissions and collects no data. Game Center sign-in is optional and used only for leaderboards; the game is fully playable without it. Tap anywhere to move both balls; weather events appear at random during play.

## URLs Apple asks for

- **Privacy Policy URL**: after you put the `release` folder online (see PUBLISHING.md), it is `https://your-site/privacy.html`. Open `release/privacy.html` first and replace `your-email@example.com` with your contact email.
- **Support URL**: the same `privacy.html` page works, because it includes a contact line.
