# Tiny Royale

Tiny Royale is a Roblox multiplayer shooter set in a miniature Indonesian world. Choose one of 12 characters, explore a shared plaza, then vote for Garden, Bathroom, Warteg or Sawah. Character mastery follows the character across arenas.

This repository contains the Luau source from Roblox Studio place version 57. It includes the client, shared modules, server, and a match selection test. The original Roblox place and media are separate.

## Project layout

| Path under `src` | Responsibility |
| --- | --- |
| `StarterPlayer/StarterPlayerScripts/TinyClient` | Input, camera, plaza, arena voting, avatar animation, shop and combat HUD |
| `ReplicatedStorage/Tiny` | Character stats, progression rules, cosmetics, shared art helpers and asset references |
| `ServerScriptService/TinyServer` | Sessions, arena construction, matches, player data and purchase validation |

## Running in Roblox Studio

1. Open a **private test copy** of a compatible place. A blank baseplate needs two additional folders under `ReplicatedStorage/Tiny` before the scripts will run.
   - `KedaiShapes` provides the models Canopy, Stone, Spire, Rim, Loop, Arc, Badge, Tile, Door, Arch, Trim, Valance, Petal, Trunk, Railing, Mug, Crown and Gable.
   - `MapViews` provides four preview models named `1` through `4`, each with a `Shot` camera CFrame attribute.
2. Use `rojo serve default.project.json` with the Rojo Studio plugin, or copy scripts into the matching paths. Files ending in `.client.luau` are LocalScripts, `.server.luau` are Scripts, and the remaining source files are ModuleScripts. Remove these suffixes when naming instances.
3. Review image and audio permissions. Replace the URIs in `SunnyAssets` for your own experience. `Atlas` slices the lobby icons and voting previews based on the imported texture dimensions.
4. Configure your own pass and developer product IDs in `Collection` and `Rules` before enabling purchases. Keep live data and purchases isolated from tests.
5. Start Play in landscape. Try **Mulai → Main → Solo → Main**, switch votes, and wait for character selection. Use a second client to test shared voting.

## Tests

In Studio Edit mode, run the contents of `tests/AllArenas.luau` in the Command Bar after the required modules and models are present. The expected return value is 48. The test checks character identity and mastery across all arena combinations. It does not simulate full matches.

## License

The source code and documentation are available under the [MIT License](LICENSE). The Tiny Royale name, logos, illustrations, models, audio and other assets referenced by ID are excluded. Obtain permission or substitute your own assets before distribution.
