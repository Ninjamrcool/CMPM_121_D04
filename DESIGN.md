# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

Our creature is a centipede on the forest floor that eats banana slugs. Playing should feel silly and lighthearted, like you are playing inside a cartoon.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| Levels in text files | Language | 3 levels with text files in levels/, one character per cell with a key mapping letters to tile types, adding levels means adding files (no code change), eating N (incremental per level) slugs to advance to next level, tests: level files parse, start cells are clear |
| Powerups | Systems | 3 powerups: mushroom (shrink/shed in size), dew (double points), molt (pass through own body like a ghost), each has its own class, adding a 4th means a new file + extra line in registry no rule change, one test per powerup |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| banana slug, food | what the player eats to grow longer | `BANANA_SLUG` in `tools/build_art.py` |
| score | points the player has, 1 per food consumed | `Session.score` in `core/session.gd` |
| powerup | an object randomly placed in the level, changes the game rules when collided with | `Powerup` in `core/powerup.gd` |

## Where things live

- `core/*` This folder is where the game's rules live. Everything that happens during each game tick is done here, such as collisions, dragon movement, or powerups. Each game tick starts in `core/session.gd`, then reach other files through function calls.
- `app/*` Here is where the game is rendered to the user. Using Godot and the models made in `art/*` and `tools/*`, the app runs an update loop, repeating calls to tick the session, then uses the session's resulting state to draw the tiles, food, powerups, and player onto the screen.

## Adding a tile kind

- Pick a name for the tile, such as "mud", use the same string for every step
- Make the 3D model in `tools/build_art.py`. Write a function which builds the tile, add its entry to the `TILES` list, then run `deno task art`.
- Add the tile to the `LEGEND` object in `core/level.gd`. Pick a character to represent it, this will be used when defining levels in `levels/*`
- Add the tile to the `TILES` list in `core/board.gd`. Define whether the tile is solid or not.


## Patterns, and what they bought us

Extract Function: Taking code from one function and moving it into another well named function. This was used a lot in functions like `_ready()` in `app/main.gd`. Ready has many responsibilities, so rather than having a function with a hundred lines, instead it reads as many independent steps after another, "build the stage, then draw the dragon, then create the food", etc. By doing this, developers can easily find the exact functionality in a function they are looking for.

Single responsibility principle: Files and classes are separated by their responsibilities. For example, `core/dragon.gd` only handles updating the dragon, `core/level.gd` only handles parsing and building level objects, and each powerup file handles only one powerup. Doing this helps keep the purpose of each file clear, letting programmers hold less in their brains while debugging.

Named Constants: Defining named constants in code as opposed to magic numbers. Constants such as `LEGEND` in `core/level.gd`, make clear the purpose of the data, that its a mapping from characters to tiles. This pattern makes code easier to read and understand, by not having mysterious numbers littered around the code. It also reduces code duplication, preventing what should be the same data from drifting apart in two different spots.

## One idea we carried over

One idea we carried over is the enemy waves from Neon Warden (E4). Similar to the waves, the levels for this game are data driven, and defined in text files in the `levels` folder. 

Without data driving levels like this, the codebase would end up with lots of code duplication and hard coded magic numbers, making future level additions more difficult.

To solve this problem, the data of the levels is extracted away from the functionality of the levels. So when new levels are added, the code behind the levels doesn't change at all.

The main difference between this implementationn and Neon Warden is the location of the data, instead of being in a table at the top of the script, its in entirely separate files in a folder. This gives the benefit of separating files into singular responsibilities, while letting potential designers tune the game without reading any of the code. 

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Metallic and roughness properties survive export | https://docs.blender.org/manual/en/5.2/addons/scene_gltf2.html "Metallic and Roughness"| Running `deno task kit` visibly shows sun reflection on metallic materials, less so on rough materials |
