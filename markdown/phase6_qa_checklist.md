# Phase 6 QA Checklist

## Automated smoke checks

- [ ] `rojo build default.project.json` passes.
- [ ] `Phase1SelfCheck.run()` returns `true`.
- [ ] `Phase2SelfCheck.run()` returns `true`.
- [ ] `Phase3SelfCheck.run()` returns `true`.
- [ ] `Phase4SelfCheck.run()` returns `true`.
- [ ] `Phase5SelfCheckV2.run()` returns `true`.
- [ ] `Phase6SelfCheck.run()` returns `true`.

## Multiplayer test matrix

Run Roblox Studio Local Server with 4 players.

- [ ] Digging outside `DigZone` is rejected.
- [ ] Dig spam is rate-limited.
- [ ] Digging during `NIGHT` is rejected.
- [ ] Place relic rejects another player's relic.
- [ ] Stealing during `DAY` is rejected.
- [ ] Stealing outside 10 studs is rejected.
- [ ] Stealing a locked pedestal is rejected.
- [ ] Two simultaneous steals transfer one relic only.
- [ ] Full inventory returns the relic to the pedestal.
- [ ] Player leave cleans profile and cooldown state.

## Persistence and monetization

- [ ] Enable Studio API access only in a private test place.
- [ ] Join, change coins/inventory, leave, rejoin; data survives.
- [ ] Simulate load failure; player is not given a blank profile.
- [ ] Autosave runs at the configured interval.
- [ ] Shutdown waits for pending saves.
- [ ] Duplicate developer-product receipt grants once.
- [ ] Unknown product remains `NotProcessedYet`.
- [ ] Replace all monetization placeholder IDs before production.

## Release gate

- [ ] No new Roblox Studio Output errors.
- [ ] Security review completed.
- [ ] Mobile and low-end device pass.
- [ ] Branch review completed.
- [ ] Publish only after explicit release approval.
