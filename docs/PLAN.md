# Pegapocalypse: game plan

**Current scope: Chapter 1 only.** Prove the movement, finish one level, then finish the chapter. Everything later is parked.
Items marked **(proposed)** are defaults that have not been confirmed.

## Decisions

| Topic | Decision |
|---|---|
| Scope | Chapter 1 only, as a test of the game |
| Resolution | 640x360 play area, taller on iPad (640x480) |
| Structure | Levels grouped into chapters. Each level ends in a boss |
| LionMayne | Main villain. Ends each chapter, stronger each time, until the final battle |
| Enemy shots | Get their own collision layer. Mack's bolts hit them instead of passing through |
| Movement | Run on the ground and fly. No gravity flip or ceiling running |
| Health | Three hits, with pickups that restore health or add lives |
| Robot Bombs | Added to the roster as an early enemy |
| Tone | Adult and nonsensical. See `STORY.md` |
| Work setup | Edit and playtest on iPad in Xogot, on a Godot 4.8 build. GitHub holds the master copy |

## Player rules

- **Flying:** hold the fly button to rise, release to sink. **(proposed)**
- **Flight energy:** flying drains it and running on the ground refills it. At zero, Mack glides down. **(proposed)**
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

## Chapter 1: The Overpass (proposed)

Built around the enemies that already have art. Boss names are placeholders.

| Level | New threats | Boss |
|---|---|---|
| 1-1 | Hairball Cat (arcing shots), Gasgun Cat (ground), Laser Meerkat (air), Scrap Barrier | Scrap Colossus: a Scrap Barrier that got up and walked |
| 1-2 | Robot Bomb, Cup-Knocker, HOA Warthog | HOA President: a double-size Warthog, made from the existing art |
| 1-3 | Bodega Raccoon, plus a remix of the rest | **LionMayne, round 1** |

LionMayne stays on the ground in round 1, which teaches the player to attack from the air. He retreats at the end.

### Level 1-1 route

The midground art is the route, left to right: train yard, ruined blocks, toll plaza, diner, junkyard. The junkyard hosts the Scrap Colossus.

The midground is 2160px wide and the screen shows 640px, so the level has about 1520px of scroll. At 25px per second that is about 60 seconds, plus the boss. **(proposed)** Relative speeds: background 0.6, midground 1, overhead 1.3, foreground 1.6. The foreground supplies the sense of speed.

### Parked until Chapter 1 is fun

- **Enemies with art:** Siren Hyena
- **Enemies without art:** Teapot, three Flying Monkeys, Spiky Drone
- **Chapters 2 and 3**, with their bosses and LionMayne's later rounds

### Level rules

- Levels are authored, not random: each is a timed list of what spawns, when, and at what height.
- Introduce each new threat alone before combining it with others.
- Every obstacle pattern must have a way through or be destructible.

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
- Live sliders for climb speed, sink speed, flight energy, and throttle speed, plus a way to save good values.
- A readout of Mack's current state, a reset button, and moving gaps to run and fly through.
- On-screen touch buttons for testing on iPad. These are a testing tool, not a release feature.
- Test order: run, take off and land, throttle, all three together, then firing.

Questions to answer: how fast Mack climbs and sinks, whether limited flight energy is fun, and whether the 640px-wide play area gives enough warning.

**Done when:** a playtester can run, fly, and throttle through the moving gaps and wants another try, and the chosen values are saved.

After this milestone, use the lab only to try out new enemies and bosses.

### 2. Playable slice
Real shooting and damage, health, flask pickup, HUD, title screen, and game over. Threats: Hairball Cat, Gasgun Cat, and Laser Meerkat, which already have animations.
**Done when:** a player can go from title to a 60-second run to game over and back, using only a keyboard or only a gamepad.

### 3. Level 1-1, finished
Final art, sound, checkpoints, lives, and the Scrap Colossus.
**Done when:** the level could be shown publicly as a demo.

### 4. Chapter 1, finished
Levels 1-2 and 1-3, the HOA President, and LionMayne round 1.
**Done when:** people who have never seen the game finish the chapter without help.

### Then decide
Continue to Chapter 2, change the game, or stop. Plan the rest using what playtests show.

## Art process

1. **Concept:** generate designs in Gemini. One character per image, side view, flat magenta background. Mack faces right and enemies face left.
2. **Approve:** settle the single pose before making any animation. Use the approved Mack as the style reference for everything else.
3. **Convert:** remove the background, scale to the real pixel grid, reduce to the shared palette, and align frames.
4. **Check in game:** judge sprites at 640x360, not at concept size.

| Item | Game size | Status |
|---|---|---|
| Mack | 104x72 frames | Idle, run, fly, and firing done. Two more gallop frames would be smoother |
| Hairball Cat, Gasgun Cat, Laser Meerkat | About 60 to 70px | Animated, including hit poses |
| Four other enemies | About 50 to 75px | Single poses done |
| Scrap Barrier | About 64x150 | Needed |
| Robot Bomb | About 40x40 | Needed |
| Bosses | 128px or taller | Needed, except HOA President |
| Level 1-1 parallax layers | 2160px wide: background, midground, overhead, foreground | Done |

**Art order:** Scrap Barrier, Robot Bomb, Scrap Colossus, LionMayne.

Before release, check each store's current rules on disclosing AI-generated content.

## Risks

| Risk | Response |
|---|---|
| Players stay in the air and ignore the ground | Limited flight energy, plus rewards and threats at both heights. Milestone 1 tests this |
| Characters blend into the detailed background | Make backgrounds darker, softer, and less outlined than characters |
| Three bosses is still a lot of work | Share one boss base, and reuse Warthog art for the HOA President |
| Xogot behaves differently from desktop Godot | Open the project in Xogot before Milestone 1 ends, and playtest there every milestone |
| Generated art looks inconsistent | One shared palette and one approved style reference |
| Shootable enemy shots make the game too easy | Limit Mack's fire rate and bolts on screen |
