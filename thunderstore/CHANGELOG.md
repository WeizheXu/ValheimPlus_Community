# Changelog

## 10.5.0

Experimental integration of upstream PRs #184, #185, #187, #188, #189 and #190.

- Restrict cooking-station fuel writes and chest pulls to the network owner.
- Refill infinite cooking-station fuel after configuration changes or ownership transfers.
- Refill oven slots immediately after auto-deposit empties a full oven.
- Restore the temporary ZNetView initialization flag even when item instantiation throws.
- Preserve exact night colors when brightness is zero, preserve alpha, and handle extreme brightness settings without producing NaN for black colors.
- Add workspace-only reference preparation and a Release package builder. Compiling no longer deploys into the game by default.

Built against Valheim 1.0.32. In-game co-op validation is pending.
