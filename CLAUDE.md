# Pegapocalypse: project context

2D 8-bit run-and-fly side-scrolling shmup. Post-apocalyptic, adult, and nonsensical, with dry, dirty humor played straight.
Hero: **Mack**, a Pegacorn (cigars, whisky, dry humor) whose horn fires his bolts. Villain: **LionMayne**.

**Status:** Milestone 1, movement lab. Mack, damage, and three enemies work. `# TODO` comments mark what is missing.

Story, character voices, and writing rules: `docs/STORY.md`.

## Technical specs

- Godot 4.8, GDScript, static typing everywhere (untyped declarations raise a warning)
- 640x360 viewport, `viewport` stretch, `expand` aspect, `integer` scale, 1280x720 test window
- 640x360 is the play area. Other screen shapes show extra scenery around it (a 13" iPad shows 640x480), so never put gameplay outside it. `Camera2D` keeps it centered
- Floor surface at y = 328, upper flight limit at y = 32 (the `Ceiling` body). Mack never runs on it
- Compatibility renderer, `Nearest` texture filter, 2D transforms snapped to pixel
- Art: crisp hard edges, no anti-aliasing, dusty muted palette with neon radioactive accents

## Player

States (`Player.MovementState`):

- `GROUND_RUN`: running on the ground
- `FLYING`: in the air

There is no gravity flip or ceiling running. That mechanic was removed.

Left/Right shifts Mack within the 640px play area.
Input actions: `move_left`, `move_right`, `fly`, `fire`.
Hold `fly` to climb, release to sink. Climbing drains `energy`; running refills it. Once empty, Mack must land and release the button before climbing again.
All movement numbers live in `scenes/player/player_tuning.tres` (`PlayerTuning`). Never hardcode them in `player.gd`.

## Movement lab

`scenes/lab/movement_lab.tscn` runs when you press Play. It wraps the real `main.tscn`, so tuning Mack there tunes him everywhere. Lab-only code stays in `scripts/lab/`.
Point `run/main_scene` back to `scenes/main/main.tscn` once the main scene has its own gameplay.

## Collision

| Layer | Name | Bit value |
|---|---|---|
| 1 | `FloorCeiling` | 1 |
| 2 | `Player` | 2 |
| 3 | `PlayerProjectile` | 4 |
| 4 | `ObstacleEnemy` | 8 |
| 5 | `EnemyProjectile` | 16 |

A `Hitbox` deals damage and is detected. A `Hurtbox` receives damage and does the detecting.

| Node | Layer | Mask |
|---|---|---|
| Floor, Ceiling | 1 | none |
| Player body | 2 | 1 |
| Player `Hurtbox` | none | 4, 5 |
| Projectile `Hitbox` | 3 | none |
| Enemy `Hitbox` | 4 | none |
| Enemy `Hurtbox` | none | 3 |
| Enemy shot `Hitbox` | 5 | none |
| Enemy shot `Hurtbox` | none | 3 |
| Gas cloud | none | 2 |

Shots set `single_use = true` on their `Hitbox`. Gas is an effect, not a shot: it slows Mack, does no damage, and bolts pass through.
Enemies cannot be hurt until they are on screen (`ObstacleBase.VULNERABLE_X`).

## Roster

Each entry has `scenes/enemies/<id>.tscn` and `scripts/enemies/<id>.gd`. Scenes inherit `obstacle_base.tscn`; scripts extend `ObstacleBase`.
Art lives in `assets/art/enemies/<id>/` unless noted.

| ID | Name | Behavior |
|---|---|---|
| `hairball_tabby` | Hairball Mortar Tabby, "Hairball Cat" (Irradiated Edition) | Bald-patch alley cat in a dented colander helmet. Swallows scrap and radioactive dust, dry-heaves twice, lobs glowing green sludge-balls that leave sizzling puddles |
| `cup_knocker` | Road-Warrior Cup-Knocker | Dead-eyed housecat on a floating duct-taped roomba or rusty shopping cart. Paws car batteries, molotovs, and propane tanks off the edge to explode below |
| `hoa_warthog` | HOA-Survivor Warthog | Sunburned, leather-clad, torn cargo shorts, cracked wraparound shades, rusted tongs. Rides a spike-wagon, enforces lawn rules, drops explosive canned beans when blasted |
| `siren_hyena` | Siren-Head Hyena | Raspy punk strapped to car speakers and megaphones. Cruises in the background; feedback and heckles temporarily scramble steering or throttle |
| `glow_dot_meerkat` | Glow-Dot Scavenger, "Laser Meerkat" | Twitchy gas-masked meerkat on a cracked drone. Sweeps a red laser to call in dive-bombing feral chrome-painted kittens shouting for "shiny" |
| `spray_pray_cat` | "Spray & Pray" Alley Cat, "Gasgun Cat" | Shady trench-coated stray with a pressurized jug. Crop-dusts neon-yellow mist that barely hurts but briefly slows Mack |
| `bodega_raccoon` | Bodega-Raccoon Sapper | Greasy, wild-eyed, dirty apron. Tosses expired tuna that leaves lingering, view-blocking stink clouds; flips Mack off on the way out |
| `flying_monkey` | Flying Monkey | One scene, three `MonkeyType` values: dynamite bomber, cyborg gunner, cymbal-clapping punk. Art in `enemies/flying_monkeys/` |
| `teapot_enemy` | Teapot Enemy | Grumpy winged gas-mask teapot that switches between ground level and the air |
| `scrap_barrier` | Scrap Barrier | Tall destructible pile of rusted cars, radioactive barrels, and road signs. Art in `assets/art/obstacles/` |
| `spiky_drone` | Spiky Drone / Saw | Oscillating hazard, `is_destructible = false` |

## Art files

- Enemy frames are named `assets/art/enemies/<id>/<id>_<pose>.png`, or `<id>.png` if there is only one pose. Shots and effects sit in the same folder.
- Enemy animations live in `scenes/enemies/<id>_frames.tres`. Ground enemies stand with their origin at y = 304. Shooters have a `Muzzle` marker.
- Level 1-1 enemies have a one-frame `hit` animation. When the Laser Meerkat is defeated, spawn `meerkat_mask.png` as a separate falling piece. `assets/art/effects/hit_spark.png` is the shared impact spark.
- One art pixel equals one game pixel. Never scale or rotate sprites in a scene.
- Mack faces right. Enemies face left.
- Level 1-1 backdrop: `overpass_background.png`, `overpass_midground.png`, `overpass_overhead.png`, and `overpass_foreground.png` in `assets/art/backgrounds/`. Each is 2160px wide: the first half of the level, then the second. A pillar hides the midground join.
- `scenes/levels/overpass_backdrop.tscn` scrolls all four at different speeds. Set `progress` from 0 (start) to 1 (end). It tints the art so characters stand out.
- The foreground draws in front of characters (`z_index = 10`) and must stay below the floor line at y = 328. The overhead layer draws behind them.
- Mack: `scenes/player/mack_frames.tres` holds `idle`, `run`, and `fly`, plus a `_fire` version of each with matching frames, so firing can swap animations without a jump. Every frame is 104x72 with hooves on row 68.
- The horn bolt and muzzle flash are separate images. Do not draw them into Mack's frames.
- Still needed: `scrap_barrier.png`

## Workflow

- The owner edits and playtests on an iPad in Xogot (a Godot editor for iPad), using a build based on Godot 4.8.
- Keep everything playable by touch in `movement_lab`.
- Do not add C#, native plugins, or editor add-ons until they are confirmed to work in Xogot.
- Pull before editing. The owner may push from Xogot.

## Conventions

- Files and folders: `snake_case`. Classes and nodes: `PascalCase`. Constants and enum values: `UPPER_SNAKE_CASE`.
- `scripts/` mirrors `scenes/`. Shared behavior goes in `scripts/components/`.
- Autoloads (`GameManager`, `AudioManager`) must not declare a `class_name`.
- Commit `.uid` and `.import` files. Never commit `.godot/`.
- Collision shapes are placeholders. An enemy that needs its own size must override the shape in its own scene, because editing the base shape changes every enemy.
- Delete a folder's `.gitkeep` once it holds a real file.

## Accessibility

- No effect may flash more than three times in one second (WCAG 2.3.1). The meerkat laser must stay steady while it sweeps, not flicker. The limit also applies to explosions and hit flashes.
- Never signal danger by color alone. Pair neon accents with shape, motion, or sound.
- Menus must work by keyboard and gamepad, with a visible focus state.

## Checks

After any script or scene change, run these with the Godot 4.8 binary:

```sh
godot --headless --path . --import
godot --headless --path . --quit-after 60
godot --headless --path . res://scenes/main/main.tscn --quit-after 60
```

None may print `ERROR` or `SCRIPT ERROR`.

## Plan and pending decisions

`docs/PLAN.md` holds the full plan, milestones, and level outline. Decided but not built yet:

- Scope is Chapter 1 only. See the plan for which enemies are in it.
- Pickups for health and lives. Mack already has three health.
- Robot Bomb joins the roster as an early enemy.
- Each level ends in a boss. LionMayne ends each chapter, stronger each time.
