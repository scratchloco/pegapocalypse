# Pegapocalypse: game plan

Build order: prove the movement, finish one level, then expand.
Items marked **(proposed)** are defaults that have not been confirmed.

## Decisions

| Topic | Decision |
|---|---|
| Structure | Levels grouped into chapters. Each level ends in a boss |
| LionMayne | Main villain. Ends each chapter, stronger each time, until the final battle |
| Enemy shots | Get their own collision layer. Mack's bolts hit them instead of passing through |
| Hover | Hold the flip button while flying |
| Health | Three hits, with pickups that restore health or add lives |
| Robot Bombs | Added to the roster as an early enemy |

## Player rules

- **Losing a life:** at zero health, Mack loses a life and restarts at the last checkpoint with full health. **(proposed)**
- **Starting lives:** two. With none left, the current level restarts. **(proposed)**
- **Checkpoints:** one mid-level, one just before the boss. **(proposed)**
- **After a hit:** about one second of invulnerability, shown by a slow blink within the flash limit. **(proposed)**

### Pickups (proposed)

| Pickup | Effect | Where it appears |
|---|---|---|
| Whisky flask | Restores one health | Dropped by Scrap Barriers and tougher enemies |
| Cigar | Adds one life | Rare. One per level, in a risky spot |

At full health, a flask gives score instead.

### Shooting enemy shots

- A bolt that hits an enemy shot destroys it, and the bolt is used up. **(proposed)**
- Explosive shots (molotovs, propane tanks, canned beans, dynamite) blow up where they are hit, so shooting one too close still hurts. **(proposed)**
- Puddles, mist, stink clouds, and the laser are effects, not shots. Bolts pass through them. **(proposed)**

## Chapters and levels (proposed)

Three chapters of three levels: nine levels, six level bosses, and three LionMayne fights. Bosses are the most expensive content, so a fourth chapter should wait until Chapter 1 is finished and fun. Boss names are placeholders.

| Level | New threats | Boss |
|---|---|---|
| **Chapter 1: The Overpass** | | |
| 1-1 | Scrap Barrier, Spiky Drone, Robot Bomb | Scrap Colossus: a Scrap Barrier that got up and walked |
| 1-2 | Teapot, dynamite monkey | The Big Kettle: a giant boiler that vents steam on one lane at a time |
| 1-3 | Hairball Tabby | **LionMayne, round 1** |
| **Chapter 2: The Suburbs** | | |
| 2-1 | HOA Warthog, Spray & Pray Cat | HOA President: issues violations, then enforces them |
| 2-2 | Cup-Knocker, cyborg monkey | The Cart Train: linked shopping carts, destroyed one at a time |
| 2-3 | Bodega Raccoon | **LionMayne, round 2** |
| **Chapter 3: The City** | | |
| 3-1 | Glow-Dot Scavenger | The Chrome Litter: a kitten swarm that acts as one boss |
| 3-2 | Siren Hyena, cymbal monkey | The Headliner: a hyena with a full wall of speakers |
| 3-3 | None. Remixes the whole roster | **LionMayne, final battle** |

### LionMayne's growth

1. **Round 1:** stays on the floor. Teaches the player to use the ceiling. He retreats.
2. **Round 2:** moves between floor and ceiling and calls in troops. He retreats, damaged.
3. **Final battle:** flips gravity as freely as Mack, over several phases. He does not retreat.

### Level rules

- Levels are authored, not random: each is a timed list of what spawns, when, and in which lane.
- Introduce each new threat alone before combining it with others.
- Every obstacle pattern must have a way through or be destructible.
- Give a clear warning before Siren Hyena scrambles controls, and keep the effect short.
- Never overlap scrambled controls with a Raccoon stink cloud.

## Technical changes needed

- **Layer 5, `EnemyProjectile`:** each shot gets a `Hitbox` on layer 5 and a `Hurtbox` that scans layer 3. Mack's `Hurtbox` scans layers 4 and 5.
- **Used-up bolts:** a `Hurtbox` must tell the `Hitbox` it registered, so the bolt can remove itself.
- **Pickups:** scan for the player's body on layer 2, so they need no layer of their own.
- **Level data:** a resource type holding each level's spawn list and boss, read by `ObstacleSpawner`.
- **New scenes:** `robot_bomb`, `enemy_projectile_base`, `pickup_base`, and `boss_base`.

## Milestones

Do not start a milestone until the previous one is done.

### 1. Movement lab
A permanent test scene, `movement_lab`, separate from the real game. Mack is a plain box.

- Uses the same `player.tscn` as the real game, never a copy.
- Live sliders for flip speed, gravity, hover time, and throttle speed, plus a way to save good values.
- A readout of Mack's current state, a reset button, and moving gaps to flip through.
- On-screen touch buttons for testing on iPad. These are a testing tool, not a release feature.
- Test order: run and flip, hover, throttle, all three together, then firing.

Questions to answer: how long a flip takes, whether Mack can reverse mid-flip, how long he can hover, and whether a 256px-wide screen gives enough warning.

**Done when:** a playtester can flip, hover, and throttle through the moving gaps and wants another try, and the chosen values are saved.

After this milestone, use the lab only to try out new enemies and bosses.

### 2. Playable slice
Real shooting and damage, health, flask pickup, HUD, title screen, and game over. Threats: Scrap Barrier, Spiky Drone, Teapot, Robot Bomb, plus one test enemy that fires shots.
**Done when:** a player can go from title to a 60-second run to game over and back, using only a keyboard or only a gamepad.

### 3. Level 1-1, finished
Final art, sound, checkpoints, lives, and the Scrap Colossus.
**Done when:** the level could be shown publicly as a demo.

### 4. Chapter 1
Levels 1-2 and 1-3, and LionMayne round 1.
**Done when:** people who have never seen the game finish the chapter without help. Decide here whether to add a fourth chapter.

### 5. Chapter 2
**Done when:** Chapters 1 and 2 play back to back with no blocking bugs.

### 6. Chapter 3 and final battle
**Done when:** the game can be completed from start to finish.

### 7. Polish and release
Difficulty tuning, options menu, accessibility review, and export builds.
**Done when:** the accessibility rules in `CLAUDE.md` pass and release builds run on every target platform.

## Art process

1. **Concept:** generate designs in Gemini. One character per image, side view, flat magenta background. Mack faces right and enemies face left.
2. **Approve:** settle the single pose before making any animation. Use the approved Mack as the style reference for everything else.
3. **Convert:** remove the background, scale to the real pixel grid, reduce to the shared palette, and align frames.
4. **Check in game:** judge sprites at 256x240, not at concept size.

| Item | Starting size |
|---|---|
| Mack | 32x32 |
| Most enemies | 24x24 to 32x32 |
| Scrap Barrier | 32x96 |
| Bosses | 64x64 to 96x96 |
| Backgrounds | 512x240, left and right edges matching |

**Art order:** Mack, Scrap Barrier, Spiky Drone, Teapot, Robot Bomb, Scrap Colossus, Overpass background.

Before release, check each store's current rules on disclosing AI-generated content.

## Risks

| Risk | Response |
|---|---|
| Flipping feels cramped on a 256px-wide screen | Milestone 1 tests this before anything depends on it |
| Nine bosses is too much work | Share one boss base. Cut Chapter 3 to two levels before cutting quality |
| Generated art looks inconsistent | One shared palette and one approved style reference |
| Shootable enemy shots make the game too easy | Limit Mack's fire rate and bolts on screen |
