# D4 dev starter (proof of concept)

A snake game where you play as a centipede on the forest floor, eating banana slugs to grow longer and advance to further areas. Made using Godot and Blender.

Game Link: https://ninjamrcool.github.io/CMPM_121_D04/

## Controls:
- Arrow keys to change directions
- Sace to restart after the game is over

## To run locally:
Clone the repository, then run `deno task setup`, `deno task doctor`, and `deno task dev` (or `deno task preview` for a web build)

## Deno commands:

| You want to | Run | What happens |
| --- | --- | --- |
| Get the tools | `deno task setup` | Downloads pinned Godot 4.7.2 and only its web export template into `.tools/` |
| Make the art | `deno task art` | Runs `tools/build_art.py` with Blender as a Python library (`bpy`), writes `art/dragon_kit.glb` and `art/dragon_kit.blend` |
| Make the art on an Intel Mac | `deno task art:lts` | Same script, Blender 4.5 LTS |
| Check this computer | `deno task doctor` | Tries every step and prints a report to paste into Canvas |
| See the kit in the game's lighting | `deno task kit` | Every piece in a row, plus a sample dragon bending through turns |
| Play it | `deno task dev` | Runs the game in a native window |
| Open the editor | `deno task edit` | The graphical editor is still there when you want it |
| Look at the kit in Blender | `deno task blender` | Opens `art/dragon_kit.blend` in the Blender app, if installed (optional) |
| Check before commit | `deno task ci` | Boundary check, format check, lint, import, tests, web export into `dist/` |
| Check that `core/` stays engine-free | `deno task boundary` | Fails if a `core/` script extends a node or uses input, the scene tree, or the screen |
| See the web build | `deno task preview` | Serves `dist/` locally |

## Layout

- `DESIGN.md`: your target, your two menu choices, and the words your project uses.

- `project.godot`, `main.tscn`, `export_presets.cfg`: Godot's own config, plain text, editable by hand.
  `project.godot` is Godot's project settings file (INI-like: `[section]` and `key=value`). It
  is kept in the exact layout Godot's editor writes, so opening the editor changes nothing;
  the editor drops comments and any setting equal to Godot's default, so explanations live
  here instead. `import/blender/enabled=false` stops Godot from importing `art/*.blend`
  (the game loads only `art/dragon_kit.glb`, and that import would need the Blender app).
- `core/session.gd`: one run at the game. It owns the board and the dragon and ticks them; rules that
  involve more than the dragon (food, score, powerups, collisions) go here. No Nodes; tested headless.
- `core/dragon.gd`: the dragon's movement on the grid (heading, a turn queue). No Nodes; tested headless.
- `core/kit.gd`: which piece (head, straight, turn, tail) goes in each cell and how far to rotate it.
- `core/board.gd`: the tile vocabulary: which kind of tile is in each cell, and what each kind
- `core/powerup.gd`: defines a base class that other powerups derive from
- `core/powerups/*`: a folder which holds different classes that inherit from `Powerup`, such as `Mushroom`
- `core/level.gd`: parses a level file into an object which holds a board
- `levels/*`: a folder of text files which get parsed into level objects in `core/level.gd`
- `app/main.gd`: the engine adapter. Keeps the clock, ticks the session, draws the dragon with four
  shared meshes, and follows it with the camera.
- `app/stage.gd`: sky, sun, glow, fog, and one instanced mesh per tile kind.
- `tools/build_art.py`: Blender as code. The dragon kit is drawn as ASCII voxel layers; edit, run
  `deno task art`, replay. Its output: `art/dragon_kit.glb` (committed; the game loads it) and
  `art/dragon_kit.blend` (gitignored; for looking around in Blender).
- `tests/`: `*_test.gd` files, run by `tests/run_tests.gd` (a tiny runner, no plugin).
- `scripts/godot.ts`: finds Godot, and fails the task when Godot prints script errors.
- `scripts/check-boundary.ts`: the `core/` boundary gate (`deno task boundary`, part of `ci`).
- `scripts/blender.ts`: finds the Blender app and opens a `.blend` in it.

## Why `scripts/godot.ts` is strict

Godot exits with code 0 even when a script fails to parse, so a plain
`godot --headless ...` would let a broken commit pass CI. The wrapper watches
Godot's output for script errors and fails instead, and the test runner treats
an unloadable test file or zero tests run as failure.

## Why `core/` has a boundary check

Same gate as D3's `deno task boundary`, for GDScript. Every script in `core/` must
extend `RefCounted` (or `Object`, `Resource`, or another `core/` class) and must not
name nodes, the scene tree, input, or the screen (`Node`, `Node3D`, `get_tree`,
`Input`, `DisplayServer`, a `$Path`, and a few more; the list is at the top of
`scripts/check-boundary.ts`). Comments and strings are ignored, and reading files
with `FileAccess` is allowed, since levels and replays are data. The check reads text,
so it is simple rather than complete: it keeps the obvious leaks out, and review keeps
the subtle ones (rules drifting into `app/`) out. To see it work, add `extends Node3D`
to a file in `core/`, run `deno task boundary`, read what it says, and undo it. The
list is yours to tighten.
