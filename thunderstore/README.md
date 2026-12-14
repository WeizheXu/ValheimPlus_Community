# Valheim Plus Community

An independent, experimental fork of [Grantapher's ValheimPlus](https://github.com/Grantapher/ValheimPlus), integrating all six PRs open on December 14, 2026. Built against Valheim **1.0.32**, using BepInExPack **5.4.2360**. Compilation and automated checks pass; this release still needs in-game co-op validation.

## Included changes

- Camera shake suppression across all shake sources (#184).
- Workbench spawn prevention radius remains separate from upgraded building range (#185).
- Stable night brightness, including weather transitions (#187).
- Oven `autoDeposit` and `autoCook` (#188).
- `infiniteFuel` for Smelter, Furnace, EitrRefinery and FrostFoundry (#189).
- FrigidKiln `stopAutoFuelThreshold` (#190).

New gameplay options are disabled by default. Enable their configuration section and the desired options. The kiln threshold limits new ice pulls; already loaded ice can still finish processing. Oven auto-deposit drops items beside the oven when no eligible chest has room, and can collect coal from already burnt slots.

## Install with r2modman

1. Duplicate your existing profile for testing, and back up your world and character before loading them with an experimental build.
2. Disable **every other Valheim Plus package** in that profile, including Grantapher's version. This fork keeps the original plugin GUID and config filename for migration, so only one V+ DLL should be enabled.
3. Install this package and its BepInExPack dependency. Before public release, use Settings → Import local mod and select the supplied ZIP.
4. Launch once to add the new settings to `BepInEx/config/org.bepinex.plugins.valheim_plus.cfg`. Existing values are preserved; the ZIP contains no replacement config.
5. For Steam co-op, the host and every joining player must install the **same fork version**. Keep `[Server] enabled`, `enforceMod` and `serverSyncsConfig` enabled on the host. Configure gameplay on the host before loading the world.

The full inherited feature list is in the [source README](https://github.com/WeizheXu/ValheimPlus_Community). Please report fork-specific issues to the fork, not to upstream maintainers.

## Credits and source

Original ValheimPlus contributors, Grantapher, Iceskull7 (#184/#185), JF10R (#187), seppp (#188/#189), and mats-johanson (#190). The complete upstream history and license are retained.

Licensed under AGPL-3.0; see LICENSE.md. [Corresponding source and build instructions](https://github.com/WeizheXu/ValheimPlus_Community). The local release directory also contains a source archive. Game assemblies and BepInEx binaries are not included in the package.
