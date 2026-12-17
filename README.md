# Impact Lite

![Impact Lite demo](screenshots/demo.png)

**Free game feel for 2D Godot 4.3+ games.** Screen shake, hit-stop, hit flashes and damage numbers, one line each, no setup.

```gdscript
ImpactLite.shake(0.4)                          # screen shake, 0 to 1
ImpactLite.hitstop(0.06)                       # freeze the game for a moment
ImpactLite.flash($Sprite2D)                    # flash a sprite white
ImpactLite.number(enemy.global_position, 12)   # floating damage number

ImpactLite.hit($Sprite2D, 12)                  # all four at once, for a typical hit
ImpactLite.hit($Sprite2D, 30, true)            # a heavy hit
```

## Install

From the Asset Library: in the Godot editor open the AssetLib tab, search for Impact Lite, then Download and Install.
The download holds only the `addons/impact_lite` folder.

By hand: copy `addons/impact_lite` into your project's `addons` folder. That's it: there's no autoload to add.
Optionally enable it under Project > Project Settings > Plugins (only so it shows in the list).

Try the demo: open `addons/impact_lite/demo/demo.tscn` and press F6. Space or click to hit, H for a heavy
hit, J to switch the juice off and on.

## Reference

| Function | What it does |
|---|---|
| `ImpactLite.shake(trauma = 0.4)` | Screen shake. Trauma adds up to 1 and calms down on its own; the shake is trauma squared, so small hits stay subtle |
| `ImpactLite.hitstop(seconds = 0.06)` | Freezes the game through `Engine.time_scale`. Overlaps don't add up (the longest wins), and your game's own time scale is given back |
| `ImpactLite.flash(item, color = WHITE, seconds = 0.12)` | Flashes a CanvasItem toward a color, keeping its shape. Nodes with their own material are left alone |
| `ImpactLite.number(position, amount, color, size = 22)` | A floating number or short text at a world position |
| `ImpactLite.hit(item, amount = null, heavy = false)` | Flash, number, shake and hit-stop together |
| `ImpactLite.stop_all()` | Stops everything and restores the camera, time scale and sprites |

Settings (static, change them any time, e.g. from an options menu):

| Setting | Default | |
|---|---|---|
| `ImpactLite.enabled` | true | Master switch |
| `ImpactLite.shake_scale` | 1.0 | 0 turns screen shake off |
| `ImpactLite.flash_scale` | 1.0 | 0 turns flashes off |
| `ImpactLite.hitstop_scale` | 1.0 | 0 turns hit-stop off |
| `ImpactLite.reduced_motion` | false | One switch for a "Reduce motion" option: no screen shake while true. Flashes, numbers and hit-stop still play |
| `ImpactLite.camera` | null | The camera to shake (empty = the current Camera2D) |

Shake moves the camera's `offset` and takes back exactly what it added, so your own camera code is never undone.
Shake and flashes run on real time, so they keep going while hit-stop freezes the game.

## Want more?

**[Impact](https://spare-parts-studio.itch.io/impact)**, the full kit, adds:

- 18 more effects: knockback, squash and stretch, sparks, shockwave rings, slow motion, camera kick, zoom punch,
  screen flash, tint, scale pop, rotation punch, jitter, blink, afterimages, sound, rumble, call method, spawn scene
- Recipes: lists of effects saved as `.tres` files and tweaked in the Inspector, with 14 ready-made ones
- Crowd safety: per-frame limits and cooldowns, and numbers and sparks drawn in one pass each
- More player settings (motion, screen flash, rumble, camera roll), 147 automated tests and full docs

Try it in your browser first: https://spare-parts-studio.itch.io/impact-demo

## Changes

- 1.0.2: the demo now gives the same count as this readme (the full kit adds 18 more effects). No code changes.
- 1.0.1: `ImpactLite.reduced_motion`, one switch for a "Reduce motion" option. Fixed: a camera freed in the
  middle of a shake (a scene change, for example) left the next camera a few pixels off.
- 1.0.0: first release.

## License

MIT. See `LICENSE`. Made by Spare Parts Studio.

Questions or bugs: sparepartsstudiohq@gmail.com
