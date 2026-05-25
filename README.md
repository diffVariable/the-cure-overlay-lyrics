# the cure :: glitch overlay 🩷

<img width="1918" height="1000" alt="image" src="https://github.com/user-attachments/assets/0765469e-5d2e-4cab-ac86-672f2976fefa" />

A transparent, always-on-top desktop overlay that flashes the chorus of **Olivia Rodrigo's "the cure"** across your screen every N minutes while you work. Lyrics arrive with a chromatic-aberration glitch, red strings of fate drawing themselves across the screen, scanlines, RGB shift, a fake "system breach" readout, and live vitals (bpm / poison level / cure).

It's a vibe overlay. You film/code/study underneath it.

---

## What you need

- **WSL** (this script uses `wslpath` and points at Windows Chrome under `/mnt/c/`)
- **Google Chrome** installed on Windows (the script auto-detects `Program Files` and `Program Files (x86)`)
- **[WindowTop](https://windowtop.info/)** — free Windows utility. Download and install it from the official site before doing anything else. You'll use it to make Chrome transparent, always-on-top, and click-through.

---

## Quick start

Clone the repo and `cd` into it:

```bash
git clone https://github.com/diffVariable/the-cure-overlay-lyrics.git
cd cure
chmod +x cure-loop.sh   # only needed once
./cure-loop.sh
```

A new fullscreen Chrome window will launch in `--app` mode (no tabs, no address bar, no chrome chrome). Leave it open.

---

## Make the overlay see-through and non-blocking with WindowTop

Once the overlay window is up, switch to WindowTop and do the following on the Chrome window:

1. **Always on top** → enable. Keeps the lyrics floating above your editor / browser / whatever.
2. **Transparency / opacity** → set to around **50%** (anywhere between 30–70% works — pick what looks good against whatever you're filming or working in).
3. **Click-through** (sometimes labelled "mouse passthrough" or "interact through window") → **enable**. This is the key one: mouse clicks fall through the overlay to the app underneath, so you can keep coding / scrolling / clicking buttons without the overlay stealing input.

Tip: keep WindowTop's tray icon handy. Toggle click-through off briefly if you want to click the overlay itself (e.g. to manually trigger a chorus — see below).

---

## How it works

- `cure-loop.sh` opens `cure-glitch.html` **once** in Chrome app mode. It does not loop the shell script — the **HTML itself** runs the schedule.
- The body has a solid dark-purple background (`#1a1825`). Chrome in `--app` mode does **not** honor a truly transparent page background (it composites white underneath even with `--default-background-color=00000000`), so a coloured body is the only way to avoid a blinding white sheet. WindowTop's opacity slider is what actually makes the whole window see-through over your desktop.
- On load, the chorus plays after a short startup delay (`STARTUP_DELAY_MS = 200ms`).
- After that, the chorus replays automatically **every `INTERVAL_MINUTES` minutes** (default: **5**). Each playthrough walks through the chorus lines one by one, syncing the giant lyric, the readout in the top-left, and the vitals in the bottom-right.
- When a chorus finishes, the screen clears and waits for the next interval.

### Chorus lines (the actual lyrics that appear)

> but my head is full of **poison** /
> and my heart is full of **doubt** /
> i got **toxins** in my bloodstream /
> you tried to **suck** them out /
> and it feels like **medication** /
> and it's **good** for me i'm sure /
> but it don't matter how your love feels **anymore** /
> it'll never be the **cure** /
> it'll never be the **cure**

---

## Keyboard / mouse controls (inside the overlay)

You only get these if click-through is **off** in WindowTop, or if you click the Chrome window's title bar to focus it first.

| Action                                              | What it does                                                                                                                                                                                                                                                       |
| --------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **Press `R`**                                       | Hard reset. Kills the current chorus (if one is playing), tears down the existing 5-min schedule, plays a fresh chorus from line 1 after 200ms, and re-arms a new 5-min interval from that moment. This is the only input that can interrupt a chorus in progress. |
| **Click anywhere**                                  | Triggers a chorus immediately — but **only if no chorus is currently playing**. Clicks during an active chorus are ignored.                                                                                                                                        |
| **Press any other key** (except `F11`, `F5`, `Esc`) | Same as click — fires a chorus only when idle, ignored mid-chorus.                                                                                                                                                                                                 |
| **`F11`**                                           | Native Chrome fullscreen toggle (passed through).                                                                                                                                                                                                                  |
| **`F5`**                                            | Reload the page (passed through).                                                                                                                                                                                                                                  |
| **`Esc`**                                           | Exit fullscreen (passed through).                                                                                                                                                                                                                                  |

**Only one chorus plays at a time.** An `isPlaying` flag guards `playChorus` — clicks, keypresses, and even the 5-min auto-interval are silently dropped if one is already in flight. The flag clears when the chorus ends naturally (or when `R` force-clears it).

---

## Tuning

All the timing knobs live at the top of the `<script>` block in `cure-glitch.html`:

```js
const STARTUP_DELAY_MS = 200; // wait before the first chorus on load
const PAUSE_AFTER_MS = 1500; // dead air after a chorus before screen clears
const INTERVAL_MINUTES = 5; // how often the chorus replays
```

Per-line timing (how long each lyric stays on screen, the readout text, the bpm/poison values) lives in the `chorus` array right below. Each entry has `text`, `duration` (ms), `readout` (array of 3 lines), `bpm`, and `poison`. Edit freely.

If Chrome isn't at the auto-detected path, edit the `CHROME=` lines near the top of `cure-loop.sh`.

### Re-tinting the overlay if the default doesn't blend with your app

The body ships with `background: #1a1825` (deep purple). At ~50% WindowTop opacity that reads as a soft purple wash over your desktop. If the tint clashes with whatever you've got underneath — too dark over a dark IDE, too cool over a warm video, too saturated against a colourful site — just change the colour. In `cure-glitch.html`, find:

```css
html,
body {
  ...
  background: #1a1825;
  ...
}
```

and swap `#1a1825` for whatever sits nicer on top of your app. A few starting points:

```css
background: #1a1825; /* default — deep purple, leans into the pink/red glow */
background: #0a0a0a; /* near-black — neutral, disappears into dark apps */
background: #2a1530; /* warmer plum */
background: #15131f; /* cooler, more navy */
background: #1f1a1a; /* warm brown-black, good over sepia/warm content */
```

Keep it a **solid** colour (no `rgba()` with alpha) — Chrome in `--app` mode forces white behind anything transparent, which defeats the whole overlay. The see-through-ness comes from WindowTop's window opacity, not from the CSS. Lower WindowTop opacity = more of your desktop bleeds through the tint; higher = more legible lyrics but more visible coloured rectangle.

---

## Stopping it

Just close the Chrome window. The script backgrounded Chrome and exited, so there's nothing else to kill.

---

## Files

- `cure-loop.sh` — launcher. Resolves the WSL path → Windows path, finds Chrome, opens the HTML in `--app` fullscreen with a transparent default background and forced dark mode.
- `cure-glitch.html` — the whole overlay: styles, the chorus data, the scheduler, and every visual effect. Self-contained — no build step, no dependencies beyond the Google Fonts CDN (VT323, Major Mono Display, Fraunces).

---

## Credits

Lyrics: "the cure" by Olivia Rodrigo. This is a fan-made desktop overlay for personal/aesthetic use — no affiliation with the artist or label.
