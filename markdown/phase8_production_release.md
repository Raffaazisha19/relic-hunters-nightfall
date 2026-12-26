# Phase 8 Production Release

**Project:** Relic Hunters: Nightfall  
**Release type:** Publish + Soft Launch  
**Status:** In progress — release gate preparation

## 1. Pre-publish approval

- [ ] [Phase 7 Visual Polish Checklist](phase7_visual_polish_checklist.md) is complete.
- [ ] [Phase 7 Release Candidate Checklist](release_checklist.md) is complete.
- [ ] Explicit go decision recorded.
- [ ] Release branch and commit SHA recorded.
- [ ] Roblox place and universe IDs verified.
- [ ] Rollback owner assigned.
- [ ] Support/contact owner assigned.
- [ ] DataStore schema version recorded.
- [ ] Monetization IDs verified in production configuration.

## 2. Production configuration

- [ ] Production Gamepass IDs configured.
- [ ] Production Developer Product IDs configured.
- [ ] Product rewards match the approved economy table.
- [ ] No test product IDs remain.
- [ ] No Studio-only fallback is enabled for production.
- [ ] Studio fallback is guarded by `RunService:IsStudio()`.
- [ ] Production DataStore load failure does not create an empty profile.
- [ ] Production DataStore load failure handles the player safely.
- [ ] DataStore name and schema version are intentional.
- [ ] Private test place and production place are clearly separated.
- [ ] Roblox permissions and API access match the intended environment.
- [ ] Thumbnail, icon, description, genre, and age rating are ready.

## 3. Final build

- [ ] `rojo build default.project.json` passes.
- [ ] Production source is synced into the intended place.
- [ ] No unreviewed Studio-only edits exist.
- [ ] No debug scripts or temporary test assets remain.
- [ ] No hardcoded secrets exist.
- [ ] Output is clean during a fresh server start.
- [ ] Phase 1–6.5 self-checks pass in Playtest Server.
- [ ] Phase 7 visual and final asset self-checks pass.
- [ ] Phase 7 Release Candidate self-check passes.
- [ ] Phase 8 release self-check passes.
- [ ] Phase 5 client self-check passes in Client context.
- [ ] Place saved before publish.

## 4. Publish procedure

1. Save the release candidate.
2. Confirm the target place and account/group owner.
3. Publish the place.
4. Record the Roblox version ID and timestamp.
5. Do not publish further changes until smoke testing completes.
6. Keep the previous known-good version available for rollback.

Record:

```text
Place ID:
Universe ID:
Version ID:
Commit SHA:
Published at:
Published by:
```

## 5. Production smoke test

Use a controlled account after publish:

- [ ] Experience opens successfully.
- [ ] Player joins without kick.
- [ ] HUD renders.
- [ ] Digging works in the dig zone.
- [ ] Artifact result appears.
- [ ] Inventory updates.
- [ ] Day/night phase changes.
- [ ] Pedestal income works.
- [ ] Stealing restrictions work.
- [ ] Relic Index opens.
- [ ] No new server/client errors appear.
- [ ] Data persists after leave/rejoin.

## 6. Soft launch

Record before launch:

```text
Cohort size:
Soft launch start (UTC):
Soft launch end (UTC):
Target region:
Maximum concurrent players:
Success criteria:
Abort threshold:
```

- [ ] Launch to a limited audience or private access group.
- [ ] Keep monetization disabled until core smoke test passes.
- [ ] Enable monetization only after receipt test approval.
- [ ] Monitor the first sessions manually.
- [ ] Collect only necessary diagnostics.
- [ ] Record player-reported blockers.
- [ ] Do not alter DataStore schema during the soft launch.

## 7. Abort conditions

Stop the launch and rollback if any occurs:

- Data loss or duplicate rewards.
- Players are kicked due to profile load failures.
- Critical RemoteEvent exploit or unauthorized reward.
- Receipt processing grants duplicate products.
- Severe server crashes or mobile performance failure.
- Economy values are materially corrupted.

## 8. Release sign-off

- [ ] Product owner approval.
- [ ] Engineering approval.
- [ ] Security approval.
- [ ] QA approval.
- [ ] Publish evidence attached.
- [ ] Monitoring owner confirmed.
