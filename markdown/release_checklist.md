# Phase 7 — Release Candidate Checklist

**Project:** Relic Hunters: Nightfall  
**Release type:** Visual Polish + Release Candidate  
**Status:** Draft

Related: [Phase 7 Visual Polish Checklist](phase7_visual_polish_checklist.md)

## 1. Scope freeze

- [ ] Feature scope frozen.
- [ ] No unresolved critical or high-severity bugs.
- [ ] All Phase 1–6.5 changes reviewed.
- [ ] [Phase 7 Visual Polish Checklist](phase7_visual_polish_checklist.md) is complete.
- [ ] Release branch created from the approved feature state.
- [ ] Every release change has a clear owner and rollback path.

## 2. Build and source validation

- [ ] `rojo build default.project.json` passes.
- [ ] `default.project.json` unchanged unless explicitly approved.
- [ ] Every `.luau` file starts with `--!strict`.
- [ ] No debug prints remain outside approved diagnostics.
- [ ] No test-only scripts remain in the production tree, or each is explicitly disabled.
- [ ] No placeholder IDs remain in monetization configuration.
- [ ] No hardcoded secrets, tokens, or credentials exist.
- [ ] `.gitignore` excludes local/editor artifacts and secrets.
- [ ] Working tree is clean except documented release files.

## 3. Automated checks

Run each in Roblox Studio Server Command Bar during Playtest:

```lua
local serverChecks = {
    { Name = "Phase 1", Module = game.ServerScriptService.Server.Tests.Phase1SelfCheck },
    { Name = "Phase 2", Module = game.ServerScriptService.Server.Tests.Phase2SelfCheck },
    { Name = "Phase 3", Module = game.ServerScriptService.Server.Tests.Phase3SelfCheck },
    { Name = "Phase 4", Module = game.ServerScriptService.Server.Tests.Phase4SelfCheck },
    { Name = "Phase 6", Module = game.ServerScriptService.Server.Tests.Phase6SelfCheckV2 },
    { Name = "Phase 6.5", Module = game.ServerScriptService.Server.Tests.Phase6_5SelfCheck },
    { Name = "Phase 6.5 gameplay", Module = game.ServerScriptService.Server.Tests.Phase6_5GameplaySelfCheck },
    { Name = "Phase 7 release candidate", Module = game.ServerScriptService.Server.Tests.Phase7ReleaseCandidateSelfCheck },
}

for _, check in serverChecks do
    print(check.Name, check.Module.run())
end

-- Run Phase 5 separately from the Client Command Bar.
print("Phase 5: run Phase5SelfCheckV2 in Client context")
```

- [ ] Phase 1 self-check returns `true`.
- [ ] Phase 2 self-check returns `true`.
- [ ] Phase 3 self-check returns `true`.
- [ ] Phase 4 self-check returns `true`.
- [ ] Phase 5 self-check V2 returns `true` in Client context.
- [ ] Phase 6 self-check V2 returns `true`.
- [ ] Phase 6.5 greybox self-check returns `true`.
- [ ] Phase 6.5 gameplay self-check returns `true`.
- [ ] Phase 7 Release Candidate self-check returns `true`.
- [ ] Phase 5 client self-check V2 returns `true` in Client context.
- [ ] Roblox Studio Output has no new errors after checks.

## 4. Server authority and exploit resistance

- [ ] Client cannot choose rarity, mutation, weight, price, owner, or reward.
- [ ] `DigRequest` validates type, zone, phase, distance, and cooldown.
- [ ] `PlaceRelicRequest` validates relic ownership, pedestal ownership, distance, and capacity.
- [ ] `StealRequest` validates phase, target, distance, shield state, ownership, and cooldown.
- [ ] Duplicate or concurrent steal transfers only one relic.
- [ ] Full thief inventory restores relic ownership and pedestal state.
- [ ] Server creates and owns all gameplay Remotes.
- [ ] Client disconnect cleanup removes profile references and cooldown state.
- [ ] No client-only value controls coins or inventory.

## 5. DataStore and monetization

- [ ] Experience is published to the intended test universe.
- [ ] **Enable Studio Access to API Services** is enabled only for the private test workflow.
- [ ] Load success preserves coins, inventory, Relic Index, capacity, and VIP state.
- [ ] Load failure never replaces valid data with an empty profile.
- [ ] Save uses `UpdateAsync` and bounded retries.
- [ ] Autosave interval is verified.
- [ ] `PlayerRemoving` save is verified.
- [ ] `BindToClose` waits for pending saves within the shutdown limit.
- [ ] Schema version and migration behavior are documented.
- [ ] Developer Product IDs and rewards are configured.
- [ ] `ProcessReceipt` grants each receipt once.
- [ ] Unknown or failed receipts return `NotProcessedYet`.
- [ ] Gamepass ownership is checked server-side.
- [ ] Test purchases use test products/account only.

## 6. Multiplayer and gameplay QA

Run Local Server with 4 players:

- [ ] All players can join without kick or load error.
- [ ] Day phase blocks stealing.
- [ ] Night phase enables stealing.
- [ ] Day/night timer stays synchronized across clients.
- [ ] Pedestal income is correct: day `1x`, night `3x`.
- [ ] Shield Lock blocks stealing until expiry.
- [ ] Two-player race for one pedestal has one winner.
- [ ] Player leaving during steal does not duplicate or delete relics.
- [ ] Player leaving during save does not lose confirmed progress.
- [ ] Auto-Dig respects server cooldown.
- [ ] Inventory capacity is enforced.

## 7. UI, accessibility, and performance

- [ ] HUD works on PC, mobile, and tablet aspect ratios.
- [ ] Relic Index opens, closes, and renders locked cards as `???`.
- [ ] Countdown uses server time.
- [ ] Notifications do not overlap or persist indefinitely.
- [ ] Touch controls are usable without keyboard input.
- [ ] Text remains readable at supported resolutions.
- [ ] Particle effects are cleaned up.
- [ ] Eclipse/Giant effects do not cause frame drops on low-end devices.
- [ ] No unbounded loops or event connection leaks exist.
- [ ] Four-player test maintains acceptable frame time and memory.

### Waiver: 4-player multiplayer test

Status: **SKIPPED by owner decision** on 2026-12-26.

Skipped scope:

- Concurrent pedestal steal race.
- Simultaneous digging cooldown behaviour.
- Player-leave during steal/save.
- Mobile navigation with multiple avatars.

Accepted risk:

- Concurrency bugs in `StealingService` remain unverified.
- Pedestal ownership handover across two sessions is unverified.

Required before public release:

- [ ] Re-run the 4-player test before the public release gate.
- [ ] Keep the experience in private/limited audience until it passes.

## 8. Release evidence

Record:

- [ ] Git branch and commit SHA.
- [ ] Roblox place/universe ID.
- [ ] Rojo version.
- [ ] Roblox Studio version.
- [ ] Test date and tester.
- [ ] Test device matrix.
- [ ] Self-check output.
- [ ] Known limitations.
- [ ] Rollback owner and procedure.

## 9. Go/no-go gate

Release is **GO** only when all are true:

- [ ] Build passes.
- [ ] Phase 1–6.5 checks pass.
- [ ] Phase 7 Visual Polish Checklist is complete.
- [ ] No critical/high security findings remain.
- [ ] DataStore load/save passes on the published test place.
- [ ] Receipt idempotency passes.
- [ ] Four-player race tests pass, or an explicit owner waiver is recorded above.
- [ ] Mobile/low-end smoke test passes.
- [ ] Monetization IDs are final.
- [ ] Rollback plan is documented.
- [ ] Explicit release approval is recorded.

## 10. Rollback plan

If a release causes data loss, economy corruption, exploit exposure, or severe runtime failure:

1. Disable affected monetization or feature entry points server-side.
2. Stop publishing new place versions.
3. Preserve logs and affected user IDs without exposing personal data.
4. Restore the last known-good place version.
5. Do not rewrite or delete DataStore data during an incident.
6. Add a migration or repair script only after data shape is verified.
7. Re-run Phase 6 checks before reopening the release gate.
