# Assets — v0.1 Apartment Vertical Slice

All sprite PNGs follow the strict naming convention from the GDD:
`[view]_[zone]_[item]_[WxH].png` (e.g. `side_apt_bed_80x48.png`,
`char_player_idle_48x64.png`). Dimensions and placement are documented in
[manifest.json](manifest.json).

## Base64 sources → real PNGs (first CI run)

This repository initially stores each sprite as `assets/<name>.png.b64`
(plain text) because the automated tooling that maintains this repo can only
push text files. `.github/workflows/build-android.yml` decodes them into real
PNGs on the first run and commits them back to `main` with a `[skip ci]`
commit, so the repo converges to normal PNG assets.

To decode locally: `base64 -d assets/ui_icon_cash_24x24.png.b64 >
assets/ui_icon_cash_24x24.png`.

## How the game loads them

Every lookup goes through `scripts/assets.gd` (`Assets.tex(file_name)`),
which resolves paths relative to `res://assets/`. If a file is missing, the
game silently falls back to procedural placeholder drawing, so the project
always runs.

## Sprite map (who uses what)

| File | Used by |
|---|---|
| `char_player_idle_48x64.png` | Player standing (`scripts/player.gd`) |
| `char_player_walk_48x64.png` | Player 4-frame walk cycle |
| `char_player_sleep_64x48.png` | Player lying in bed (intro) |
| `char_player_face_closeup_128x128.png` | Sink mirror mini-game face |
| `side_apt_wall_bg_64x64.png` | Living-room wall (tiled) |
| `side_apt_bathroom_wall_64x64.png` | Bathroom wall (tiled, x 780–1250) |
| `side_apt_floor_64x32.png` | Floor (tiled) |
| `side_apt_window_64x64.png` | Wall decor |
| `side_apt_door_48x80.png` | Wall decor (front door) |
| `side_apt_wall_decor_32x32.png` | Wall decor (poster) |
| `side_apt_bed_80x48.png` | Bed station |
| `side_apt_fridge_closed_48x80.png` | Fridge station |
| `side_apt_sink_48x64.png` | Sink station |
| `side_apt_toilet_40x48.png` | Toilet station |
| `side_apt_shower_56x80.png` | Shower station |
| `side_apt_tv_stand_64x48.png` | TV station (off) |
| `side_apt_tv_on_64x48.png` | TV station (2-frame glow while watching) |
| `ui_fridge_open_bg_320x480.png` | Fridge popup background |
| `ui_mirror_frame_256x256.png` | Sink mirror close-up |
| `ui_shower_body_160x320.png` | Shower body silhouette |
| `ui_dirt_spot_32x32.png` | Shower dirt patches |
| `ui_soap_bubble_24x24.png` | Shower soap-bubble particles |
| `ui_water_splash_32x32.png` | Sink splash particles |
| `ui_phone_frame_240x420.png` | Phone overlay bezel |
| `ui_icon_*_24x24.png` | HUD meter icons + cash/card |
| `ui_icon_phone_32x32.png` | Action drawer Phone button |
| `ui_btn_arrow_left/right_48x48.png` | Movement touch buttons |
| `ui_btn_interact_64x64.png` | Context interact button |
| `ui_btn_drawer_toggle_48x24.png` | Action drawer toggle |
| `item_food_*_32x32.png`, `item_drink_*_32x32.png` | Fridge item icons |
