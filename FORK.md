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
