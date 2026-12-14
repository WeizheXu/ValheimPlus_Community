# Valheim Plus Community

Independent experimental fork: https://github.com/WeizheXu/ValheimPlus_Community

## Scope and review snapshot

Reviewed all **six open PRs** on Grantapher/ValheimPlus on 2026-12-14, including their complete diffs, conversation comments and inline review comments. Upstream baseline: `5c4470ac4cd0b914e2864a5fbcea164231b6f9a8`. Closed PRs and the original valheimPlus repository's separate PR queue are outside this snapshot.

All six were merged with their original commit history. None were dropped. The changes below supplement those merges; they have not been submitted upstream.

| PR / author | Reviewed head | Decision and review notes |
| --- | --- | --- |
| [#184](https://github.com/Grantapher/ValheimPlus/pull/184), Iceskull7 | `39cc16924b2398fbae7f89b14f22c799ea76eb15` | Integrated. Central camera update catches shake sources the Player.Awake change missed. Clears accumulated intensity; native shake resumes when disabled. Prefix skip documented. |
| [#185](https://github.com/Grantapher/ValheimPlus/pull/185), Iceskull7 | `a7dad9652e768bd1b8cbc1e30b4e5a3fa6f7f315` | Integrated. Supports capsule/sphere PlayerBase colliders and restores independent spawn radius after extension refresh. Keeps zero fallback and positive building-range guard. |
| [#187](https://github.com/Grantapher/ValheimPlus/pull/187), JF10R | `e57cd7d08f593a3f4ca87b2b1db352f80b078c85` | Integrated latest revision, including weather-transition restoration fix. Added exact zero no-op (HDR included), alpha preservation and handling of nonfinite/extreme settings. Tested built code with actual Unity Color and game EnvSetup types. |
| [#188](https://github.com/Grantapher/ValheimPlus/pull/188), seppp | `7ef96a2f343da10d5f870d82eeb861d20ae9eeb8` | Integrated. Owner-only slot automation, in-use chest exclusion, rollback on rejected input, and no-room world drop retained. Fixed stale free-slot decision after emptying a full oven and exception-safe restoration of global ZNetView initialization flag. Checked native 1.0.32 cooking/slot/RPC implementation. |
| [#189](https://github.com/Grantapher/ValheimPlus/pull/189), seppp | `5eca7d5cfbe846b897e7066bc26f71ed585a7a22` | Integrated. New options default off; raw materials still required. Cooking-station fuel writes/pulls now require network ownership, and infinite fuel refills each update to handle empty stations and ownership/config changes. Smelter refills remain ahead of chest-pull throttle. |
| [#190](https://github.com/Grantapher/ValheimPlus/pull/190), mats-johanson | `cccee08df09eaee393cc61da9371d4d98a9ea5c8` | Integrated. Frigid Kiln threshold gates ice (fuel), rather than the unused ore queue. Uses conversion output to count Frozen Fuel. Zero/negative disables threshold. Loaded ice continues processing, so this is not a hard output cap. |

PR authors report in-game testing on several changes. Those reports are not our own co-op validation. Chest automation retains upstream's local inventory/network helper model; two-player ownership changes and concurrent chest access require in-game testing.

## Validation performed

- Release compilation and ILRepack against locally installed Valheim 1.0.32 assemblies: **zero warnings, zero errors**.
- Existing MapPinSync suite: **all passed** (host/client propagation, persistence, duplicate/removal behavior, malformed messages).
- Integration executable: **19 checks passed**, covering brightness edge cases, all four shared night colors restored across 9,000 updates, and existence of the eight affected game patch targets.
- The integration executable runs managed methods in the built DLL against real game types. It does **not** install Harmony patches, run Unity, or exercise real multiplayer networking.
- No game install, r2modman profile, world, character or existing configuration was changed by building.

## Rebuild on Windows

Requires .NET 8 SDK, NuGet CLI, a Valheim install and the BepInEx core directory from an r2modman profile. No Visual Studio installation is required. Dependencies are restored from NuGet. `tools/Publicize` uses Mono.Cecil 0.11.6; the old upstream publicizer fails on some current game assemblies.

```powershell
./bin/build-community.ps1 `
  -GamePath 'C:/Program Files (x86)/Steam/steamapps/common/Valheim' `
  -BepInExCore "$env:APPDATA/r2modmanPlus-local/Valheim/profiles/1.1/BepInEx/core" `
  -Dotnet "$PWD/temp/dotnet/dotnet.exe" `
  -Nuget "$PWD/temp/tools/nuget.exe"
```

Omit `-Dotnet` and `-Nuget` if both tools are on PATH. This workspace has local tools in `temp`, which is ignored by Git and absent from source archives. A fresh checkout can install the SDK from Microsoft's official .NET site and NuGet CLI from nuget.org. Build references are copied into `temp/game`; publicizing never modifies the installed game. Build deployment is now opt-in through `-p:DeployToGame=true` and is not used by this workflow.

After committing all source changes, run:

```powershell
./bin/package-community.ps1
```

The script checks DLL/source/manifest versions, requires a clean source tree, creates the Thunderstore ZIP and matching `git archive` source ZIP, and records source commit and DLL SHA-256 in `build-info.json`. It refuses to overwrite an existing package. Rebuild after source edits; the version check alone cannot detect same-version stale code. Use the community scripts: upstream's `create_releases.sh` / `publish_release.py` retain historical Grantapher publishing targets and are not this fork's release workflow.

## Co-op acceptance tests before public release

Use duplicated r2modman profiles, the same fork on host and guest, and a backed-up or disposable world. Disable all other V+ packages. See [package installation instructions](thunderstore/README.md).

1. Start both clients and check logs for Harmony failures, missing methods and config sync errors. Join a locally hosted world with version enforcement and host config synchronization enabled.
2. Enable oven autoCook/autoDeposit. Verify exact input/output counts with empty, full, open, out-of-range and warded chests. Fill every oven slot, confirm a newly freed slot refills, and test leaving/re-entering the area. Repeat with the guest owning the area, then disconnect that guest.
3. Enable each new infiniteFuel option with autoFuel on/off. Verify fuel is not removed from chests, input material is still consumed, and behavior survives ownership transfer. Turn infiniteFuel off and verify normal consumption resumes.
4. Test Frigid Kiln thresholds at zero and a small positive number; remove Frozen Fuel from a chest to resume pulls. Account for ice already loaded and output on the ground.
5. Observe night brightness for several minutes and across weather changes. Verify zero restores original brightness. Test camera shake on/off and first-person mode.
6. Use different workbench build/spawn radii; add/remove extensions and reload the area. Verify build upgrades do not overwrite the spawn radius.
7. Save, quit, reload and reconnect. Confirm machine inventories and config remain consistent.

Public Thunderstore upload is pending these runtime checks. A successful build is not a claim of in-game compatibility with every other mod in a profile.

## Identity and distribution

Package: `ValheimPlus_Community`, package version `10.5.0`, plugin `10.5.0.0-community.1`. Plugin GUID/config filename are preserved to migrate existing V+ configurations and prevent side-by-side use. Minimum compatible fork version is bumped to `10.5.0.0`. Update checks point at this fork.

Retains upstream AGPL-3.0 license and attribution. The Thunderstore package includes the license and links to corresponding source; the local release includes a matching source archive. Do not redistribute proprietary game reference assemblies. BepInExPack is a dependency, not bundled into the package.
