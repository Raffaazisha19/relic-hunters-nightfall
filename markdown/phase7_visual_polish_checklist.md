# Phase 7 — Visual Polish & Release Candidate

**Project:** Relic Hunters: Nightfall  
**Status:** Draft

## 1. Map contract freeze

- [ ] Phase 6.5 greybox self-check passes.
- [ ] Phase 6.5 gameplay self-check passes.
- [ ] Phase 7 Release Candidate self-check passes.
- [ ] `Workspace.Map` layout contract is frozen.
- [ ] `Workspace.Pedestals` remains compatible with `StealingService`.
- [ ] `Map.DigZone` remains compatible with `DiggingService`.
- [ ] Every pedestal retains `DisplayPoint`.
- [ ] Spawn and base positions are recorded.
- [ ] Map layout changes require review.

## 2. Visual design

- [ ] Visual direction approved.
- [ ] SafeHub has a clear landmark.
- [ ] DigZone has a readable excavation landmark.
- [ ] Shop is visually distinct.
- [ ] Player bases are visually distinguishable.
- [ ] Pedestals remain visible at interaction distance.
- [ ] Day/night lighting supports gameplay readability.
- [ ] UI colors remain readable in both phases.

## 3. Assets and governance

- [ ] Every external asset has source and asset ID recorded.
- [ ] Creator Store asset scripts inspected.
- [ ] Unneeded scripts, remotes, and permissions removed from imported assets.
- [ ] Asset ownership/license reviewed.
- [ ] No asset changes gameplay instance names or paths.
- [ ] No unapproved external assets remain.

## 4. Performance budget

Record approved limits before final polish:

```text
Target mobile FPS:
Max active ParticleEmitters:
Max dynamic lights:
Max decorative BaseParts:
Max texture resolution:
Max memory target:
```

- [ ] Particle effects stay within budget.
- [ ] Decorative parts stay within budget.
- [ ] Dynamic lights stay within budget.
- [ ] VFX clean up after completion.
- [ ] No new unbounded per-frame loop exists.
- [ ] Low-end mobile smoke test passes.

## 5. Device validation

- [ ] PC keyboard/mouse.
- [ ] Mobile touch controls.
- [ ] Tablet resolution.
- [ ] Low-end mobile device.
- [ ] Camera does not clip or trap players.
- [ ] Core interactions remain accessible without precision jumping.
- [ ] HUD and Relic Index remain readable.

## 6. Regression gates

- [ ] `rojo build default.project.json` passes.
- [ ] Phase 1–4 server checks pass in Playtest.
- [ ] Phase 5 client check passes in Client context.
- [ ] Phase 6 server check passes in Playtest.
- [ ] Phase 6.5 greybox check passes.
- [ ] Phase 6.5 gameplay check passes.
- [ ] Four-player Local Server test passes.
- [ ] Roblox Studio Output has no new errors.

## 7. Exit criteria

- [ ] Visual polish complete within the approved budget.
- [ ] Map contract unchanged or reviewed.
- [ ] No critical/high bug remains.
- [ ] Release evidence recorded.
- [ ] Rollback version recorded.
- [ ] Explicit Release Candidate approval recorded.
