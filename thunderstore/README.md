# Valheim Plus Community

**Temporary personal-use fork.** I made this fork for my own Valheim co-op game. It may not receive regular maintenance or updates. Please follow the original project for future releases and switch back once it includes the fixes or features you need. [Grantapher/ValheimPlus](https://github.com/Grantapher/ValheimPlus)

## Features added since Grantapher’s 10.4.0

- **Oven automation.** `autoCook` loads raw food from nearby chests, and `autoDeposit` moves cooked food into them. If no eligible chest has room, the oven drops the food nearby. [PR #188](https://github.com/Grantapher/ValheimPlus/pull/188)
- **Infinite fuel.** The Smelter, Blast Furnace, Eitr Refinery, and Frost Foundry each get an opt-in `infiniteFuel` setting. They still need raw materials. [PR #189](https://github.com/Grantapher/ValheimPlus/pull/189)
- **Frigid Kiln stock limit.** `stopAutoFuelThreshold` pauses automatic ice pulls when nearby chests hold the configured amount of Frozen Fuel. The kiln can still process ice it already holds. [PR #190](https://github.com/Grantapher/ValheimPlus/pull/190)

These options default to off. Enable the relevant config section and setting to use them.

## Fixes since Grantapher’s 10.4.0

- `disableCameraShake` now applies to all sources of camera shake. [PR #184](https://github.com/Grantapher/ValheimPlus/pull/184)
- Workbench upgrades no longer overwrite the configured enemy spawn prevention radius. [PR #185](https://github.com/Grantapher/ValheimPlus/pull/185)
- Night brightness stays steady over time and through weather transitions. A multiplier of zero preserves the original colors. [PR #187](https://github.com/Grantapher/ValheimPlus/pull/187)
- Follow-up fixes keep cooking-station fuel changes on the peer that owns the station and let oven automation refill slots in the same update that it empties them. [Integration review and build instructions](https://github.com/WeizheXu/ValheimPlus_Community/blob/main/FORK.md)

Built against Valheim **1.0.32**. The build and automated tests passed. Live co-op testing is pending. Host and guests should use the same fork version and disable other Valheim Plus packages in their r2modman profiles.

Credits go to the original Valheim Plus contributors, Grantapher, and the authors of the linked PRs. [Source and AGPL-3.0 license](https://github.com/WeizheXu/ValheimPlus_Community)
