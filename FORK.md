# directivegames/lune-test

Directive Games' fork of [pigxity-games/lune-test](https://github.com/pigxity-games/lune-test), the Luau test runner for [roblox-mono](https://github.com/directivegames/roblox-mono). roblox-mono has it as a git submodule at `tools/lune-test`, and `pnpm test` bundles it from source.

## Branches

- `main`: upstream's `main`, unchanged. The fork started from upstream release 0.3.2 (`044b7da`).
- `roblox-mono`: `main` plus our changes. roblox-mono's submodule follows this branch.

## Our changes

Each change is its own commit on `roblox-mono`, and is listed here.

| Change | Why |
| --- | --- |
| This file | Records the fork and its changes |
| GUI, constraint, styling, Humanoid and value classes | Game code creates them at load time; they were "Unsupported fake instance type" |
| Class behaviours: Humanoid state and death, pivots, StyleRule properties; `FindFirstChild(name, recursive)`, `DescendantAdded`, `ResetPropertyToDefault`, mounted modules listed before they are required | Code that kills characters, places models, links UI styles, or lists a folder of modules |
| Vector `Magnitude` and `Unit`, `Font`, Roblox `typeof` | Common reads that were nil or "table" |
| ServerStorage, UserInputService, `CharacterAppearanceLoaded`, the input, humanoid, font, animation and UI enums | Client and character code reads them at load time |
| CFrame with a real rotation, kept and composed by operators | Aiming, facing and teleport code reads LookVector after moving a CFrame |
| ContextActionService, RaycastParams, OverlapParams, and the material, part type and raycast filter enums | Weapon, ability and targeting code builds params and binds actions at load time |
| `MeshPart`, and `Part.Shape` starting as `Block` | Placement code trusts a block Part's bounds, which are its shape, and checks a mesh's real geometry |
| Module tree and bytecode reused across sandboxes | Each case built a fresh sandbox from scratch: Perseus's suite took 280 s, now 40 s |
| ReplicatedFirst, whose `RemoveDefaultLoadingScreen` does nothing | Loading screens run from it, and server code reads their config there |
| TweenService and TweenInfo, with tweens that finish at once, and the easing and playback state enums | Loading screens build their fades at load time |

## Rules for a change

- Fake real Roblox classes, datatypes and services, the way upstream's `AGENTS.md` asks. Nothing specific to one game: a game's own fakes stay in its tests.
- Add a test under `test/` with each change, and keep upstream's whole suite passing: `lune run src/main.lua` from this folder.
- Prefer small commits that could go upstream as a pull request.

## Make a change from roblox-mono

1. In `tools/lune-test`, check out `roblox-mono` (a submodule starts on a detached commit), change the source, and add a test.
2. Run `lune run src/main.lua` here, then `pnpm test` from the roblox-mono root. `pnpm test` rebuilds the bundle every run, so it uses your working copy.
3. Commit here, add a row to the table above, and push `roblox-mono`.
4. In roblox-mono, commit the new submodule commit (`git add tools/lune-test`).

## Take an upstream release

Merge the release tag into `main` (a fast-forward), then merge `main` into `roblox-mono`, run both test suites, and move roblox-mono's submodule to the result.

## Build

`darklua process src/main.lua dist/lune-test.luau` builds the one-file runner, as upstream does for its releases (darklua 0.18.0, `.darklua.json`). From a Windows checkout the bundle has CRLF line endings; roblox-mono's build converts them to LF, which makes upstream's source build byte-for-byte to the 0.3.2 release file.
