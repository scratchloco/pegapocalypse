# Pegapocalypse: project context

2D 8-bit gravity-flipping side-scrolling shmup. Post-apocalyptic, adult, dry dirty humor, slightly whimsical.
Hero: **Mack**, a Pegacorn (cigars, whisky, dry humor) whose horn fires his bolts. Villain: **LionMayne**.

**Status:** scaffold only. `# TODO` comments mark where logic belongs.

## Technical specs

- Godot 4.8, GDScript, static typing everywhere (untyped declarations raise a warning)
- 256x240 viewport, `viewport` stretch, `integer` scale, 1024x960 test window
- Compatibility renderer, `Nearest` texture filter, 2D transforms snapped to pixel
- Art: crisp hard edges, no anti-aliasing, dusty muted palette with neon radioactive accents

## Player

States (`Player.MovementState`):

- `GROUND_RUN`: running on the floor
- `CEILING_RUN`: inverted (`flip_v = true`) on the underside of the ceiling
- `FLYING`: mid-air between the two, with brief flap/hover control

Left/Right shifts Mack within the 256px screen width.
Input actions: `move_left`, `move_right`, `flip_gravity`, `fire`.

## Collision

| Layer | Name | Bit value |
|---|---|---|
| 1 | `FloorCeiling` | 1 |
| 2 | `Player` | 2 |
| 3 | `PlayerProjectile` | 4 |
| 4 | `ObstacleEnemy` | 8 |

A `Hitbox` deals damage and is detected. A `Hurtbox` receives damage and does the detecting.

| Node | Layer | Mask |
|---|---|---|
| Floor, Ceiling | 1 | none |
| Player body | 2 | 1 |
| Player `Hurtbox` | none | 4 |
| Projectile `Hitbox` | 3 | none |
| Enemy `Hitbox` | 4 | none |
| Enemy `Hurtbox` | none | 3 |

## Roster

Each entry has `scenes/enemies/<id>.tscn` and `scripts/enemies/<id>.gd`. Scenes inherit `obstacle_base.tscn`; scripts extend `ObstacleBase`.
Art lives in `assets/art/enemies/<id>/` unless noted.

| ID | Name | Behavior |
|---|---|---|
| `hairball_tabby` | Hairball Mortar Tabby (Irradiated Edition) | Bald-patch alley cat in a dented colander helmet. Swallows scrap and radioactive dust, dry-heaves twice, lobs glowing green sludge-balls that leave sizzling puddles |
| `cup_knocker` | Road-Warrior Cup-Knocker | Dead-eyed housecat on a floating duct-taped roomba or rusty shopping cart. Paws car batteries, molotovs, and propane tanks off the edge to explode below |
| `hoa_warthog` | HOA-Survivor Warthog | Sunburned, leather-clad, torn cargo shorts, cracked wraparound shades, rusted tongs. Rides a spike-wagon, enforces lawn rules, drops explosive canned beans when blasted |
| `siren_hyena` | Siren-Head Hyena | Raspy punk strapped to car speakers and megaphones. Cruises in the background; feedback and heckles temporarily scramble steering or throttle |
| `glow_dot_meerkat` | Glow-Dot Scavenger | Twitchy gas-masked meerkat on a cracked drone. Sweeps a flickering red laser to call in dive-bombing feral chrome-painted kittens shouting for "shiny" |
| `spray_pray_cat` | "Spray & Pray" Alley Cat | Shady trench-coated stray with a pressurized jug. Crop-dusts neon-yellow mist that barely hurts but briefly slows Mack |
| `bodega_raccoon` | Bodega-Raccoon Sapper | Greasy, wild-eyed, dirty apron. Tosses expired tuna that leaves lingering, view-blocking stink clouds; flips Mack off on the way out |
| `flying_monkey` | Flying Monkey | One scene, three `MonkeyType` values: dynamite bomber, cyborg gunner, cymbal-clapping punk. Art in `enemies/flying_monkeys/` |
| `teapot_enemy` | Teapot Enemy | Grumpy winged gas-mask teapot that flips between floor and ceiling |
| `scrap_barrier` | Scrap Barrier | Tall destructible pile of rusted cars, radioactive barrels, and road signs. Art in `assets/art/obstacles/` |
| `spiky_drone` | Spiky Drone / Saw | Oscillating hazard, `is_destructible = false` |

## Expected art files

- `assets/art/player/`: `mack_ground_run.png`, `mack_fly.png`, `mack_horn_bolt.png`
- `assets/art/obstacles/`: `scrap_barrier.png`
- `assets/art/backgrounds/`: `bg_sky_far.png`, `bg_city_mid.png`, `bg_overpass_near.png`

## Conventions

- Files and folders: `snake_case`. Classes and nodes: `PascalCase`. Constants and enum values: `UPPER_SNAKE_CASE`.
- `scripts/` mirrors `scenes/`. Shared behavior goes in `scripts/components/`.
- Autoloads (`GameManager`, `AudioManager`) must not declare a `class_name`.
- Commit `.uid` and `.import` files. Never commit `.godot/`.
- Collision shapes are placeholders. An enemy that needs its own size must override the shape in its own scene, because editing the base shape changes every enemy.
- Delete a folder's `.gitkeep` once it holds a real file.

## Accessibility

- No effect may flash more than three times in one second (WCAG 2.3.1). This applies to the meerkat laser, explosions, and hit flashes.
- Never signal danger by color alone. Pair neon accents with shape, motion, or sound.
- Menus must work by keyboard and gamepad, with a visible focus state.

## Checks

After any script or scene change, run these with the Godot 4.8 binary:

```sh
godot --headless --path . --import
godot --headless --path . --quit-after 60
```

Neither may print `ERROR` or `SCRIPT ERROR`.

## Plan and pending decisions

`docs/PLAN.md` holds the full plan, milestones, and level outline. Decided but not built yet:

- Enemy shots move to a new layer 5, `EnemyProjectile`. Mack's bolts hit them.
- Hover: hold `flip_gravity` while flying.
- Three health, with pickups for health and lives.
- Robot Bomb joins the roster as an early enemy.
- Each level ends in a boss. LionMayne ends each chapter, stronger each time.
