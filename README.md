# 2D Life Sim & Manager — v0.1 Apartment Vertical Slice

2D pixel-art life-simulation & business manager for Android, built with
**Godot 4.7 (Compatibility / OpenGL 3.3)**. This is the first playable
vertical slice: waking up in a side-view cutaway apartment with the five core
life meters, a working clock/calendar, money, and interactive stations.

## Gameplay in v0.1

- **Opening intro** — the player wakes up in bed with the subtitle
  *"New life, new day. Let's get started."* The Fridge is highlighted as the
  first goal afterwards.
- **Stations** — Fridge (eat/drink, items are consumed), Sink (mirror
  close-up, tap the face to splash water), Toilet (timed action), Shower
  (scrub dirty body zones with soap bubbles), TV (animated glow, small Energy
  boost, advances the clock).
- **HUD** — 5 icon+bar meters (Hunger, Thirst, Energy, Hygiene, Bladder),
  calendar + clock, Cash and Card balances, bottom-center action drawer with
  a placeholder Phone overlay.

## Controls

| Action | Touch | Keyboard (desktop testing) |
|---|---|---|
| Move | bottom-left `◀` `▶` buttons | `A`/`D` or `←`/`→` |
| Interact | bottom-right button (appears near a station) | `E` or `Space` |
| Actions drawer | bottom-center toggle | — |
| Close overlay | `Exit`/`Close` button | `Esc` |

## Architecture

- `scripts/world_state.gd` — autoloaded **single source of truth** (GDD §2
  engineering rule): meters, date/time, money, fridge inventory. All scenes
  (future top-down city and side-view interiors) read/write through it.
- `scenes/apartment_side.tscn` — side-view cutaway room; stations, player and
  overlays are built in code so real sprites can be swapped in without
  touching the scene file.
- `assets/` — pixel-art sprites following the manifest naming convention
  (`[view]_[zone]_[item]_[WxH].png`), documented in `assets/manifest.json`.
  Every loader falls back to procedural placeholder drawing if a file is
  missing.
- Nearest-neighbor filtering is enabled globally
  (`rendering/textures/canvas_textures/default_texture_filter = 0`).

## Cloud build (GitHub Actions)

`.github/workflows/build-android.yml` runs on every push to `main` using the
`barichello/godot-ci:4.7.1` container and produces
`build/android/life-sim-debug.apk` as the `life-sim-debug-apk` artifact.
Keystores and secrets are never committed (see `.gitignore`); debug builds
are signed with the container's debug keystore.

> Note: on the very first CI run, sprites stored as `assets/*.png.b64` are
> decoded into real PNGs and committed back automatically
> (`[skip ci]`, runs once).

## Repository layout

```
my-life-sim/
├── .github/workflows/build-android.yml
├── .gitignore
├── project.godot          # Compatibility renderer, Nearest filter, WorldState autoload
├── export_presets.cfg     # Android preset named "Android" (committed on purpose)
├── icon.svg
├── scenes/                # Side-view (top-down city comes later)
├── scripts/               # WorldState autoload, player, stations, UI
└── assets/                # Pixel sprites + manifest.json
```
