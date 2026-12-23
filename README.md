# Pegapocalypse

A 2D 8-bit run-and-fly side-scrolling shoot 'em up. Post-apocalyptic, adult, dirty, and nonsensical.

**Status:** early prototype. Press Play to try the movement lab, where you can control Mack and tune how he feels.

## Premise

The world ended on a Tuesday because of a shampoo, and all flying was cancelled because nobody paid the bill. Mack is a washed-up birthday party Pegacorn with a cigar habit and the last Lifetime Flight Plan on Earth. LionMayne, a hair care tycoon with an army of wasteland misfits, flying monkeys, teakettles, and robot bombs, stole Mack's last good whisky to use as conditioner. Mack would like it back.

Full story (with spoilers): [`docs/STORY.md`](docs/STORY.md).

## Core loop

- **Run and fly:** gallop along the ground, or take to the air.
- **Throttle:** move left and right within the screen to time attacks and dodges.
- **Shoot:** fire cyan/green bolts from Mack's horn.

## Tech specs

| Setting | Value |
|---|---|
| Engine | Godot 4.8 (standard build), typed GDScript |
| Virtual resolution | 640x360, growing taller on squarer screens (640x480 on a 13" iPad) |
| Test window | 1280x720 (exact 2x) |
| Stretch | `viewport` mode, `expand` aspect, `integer` scale |
| Rendering | Compatibility renderer, `Nearest` filter, 2D transforms snapped to pixel |

## Local setup

1. Install [Godot 4.8](https://godotengine.org/download/).
2. Clone the repo:

   ```sh
   git clone https://github.com/scratchloco/pegapocalypse.git
   ```

3. In the Godot Project Manager, choose **Import** and select `project.godot`.
4. Press **F5** to run (on iPad, use the Play button). This opens the movement lab.

### On iPad

Development happens in [Xogot](https://xogot.com), a Godot editor for iPad. Use a build based on Godot 4.8. Clone the repo from inside the app, and always pull before editing.

## Default controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Throttle left / right | Arrow keys or A / D | Left stick or D-pad |
| Fly (hold) | Space | Bottom face button (A / Cross) |
| Fire | J or X | Left face button (X / Square) |

In the movement lab, Tab or the Start button opens the tuning panel, and touch buttons appear on screen.

Change these in **Project Settings > Input Map**.

## Project layout

| Path | Contents |
|---|---|
| `assets/` | Art, audio, and fonts |
| `scenes/` | Scenes, grouped by main, player, enemies, and UI |
| `scripts/` | Scripts, in folders that mirror `scenes/`, plus autoloads, components, and spawners |
| `CLAUDE.md` | Full specs, conventions, and enemy roster |
