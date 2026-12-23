# Pegapocalypse

A 2D 8-bit gravity-flipping side-scrolling shoot 'em up. Post-apocalyptic, adult, dry, dirty, and slightly whimsical.

**Status:** scaffold only. Scenes and scripts are placeholders with no gameplay yet.

## Premise

Mack is a lone Pegacorn with a fondness for cigars, whisky, and dry humor. He flies and gallops across a ruined landscape of crumbling overpasses, rusted cars, and toxic puddles, fighting back against LionMayne's growing army of wasteland misfits, flying monkeys, teakettles, and robot bombs.

## Core loop

- **Flip gravity:** run on the floor, run inverted on the ceiling, or fly between the two.
- **Throttle:** move left and right within the screen to time flips and dodges.
- **Shoot:** fire cyan/green bolts from Mack's horn.

## Tech specs

| Setting | Value |
|---|---|
| Engine | Godot 4.8 (standard build), typed GDScript |
| Virtual resolution | 256x240 |
| Test window | 1024x960 (exact 4x) |
| Stretch | `viewport` mode, `integer` scale |
| Rendering | Compatibility renderer, `Nearest` filter, 2D transforms snapped to pixel |

## Local setup

1. Install [Godot 4.8](https://godotengine.org/download/).
2. Clone the repo:

   ```sh
   git clone https://github.com/scratchloco/pegapocalypse.git
   ```

3. In the Godot Project Manager, choose **Import** and select `project.godot`.
4. Press **F5** to run. An empty gray screen is expected until art and gameplay land.

## Default controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Throttle left / right | Arrow keys or A / D | Left stick or D-pad |
| Flip gravity | Space | Bottom face button (A / Cross) |
| Fire | J or X | Left face button (X / Square) |

Change these in **Project Settings > Input Map**.

## Project layout

| Path | Contents |
|---|---|
| `assets/` | Art, audio, and fonts |
| `scenes/` | Scenes, grouped by main, player, enemies, and UI |
| `scripts/` | Scripts, in folders that mirror `scenes/`, plus autoloads, components, and spawners |
| `CLAUDE.md` | Full specs, conventions, and enemy roster |
