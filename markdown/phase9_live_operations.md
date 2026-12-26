# Phase 9 Live Operations

**Project:** Relic Hunters: Nightfall  
**Operations type:** Monitoring, incident response, and balancing  
**Status:** Draft

## 1. Daily health check

- [ ] Experience availability checked.
- [ ] Server error Output reviewed.
- [ ] Client error reports reviewed.
- [ ] DataStore load/save failures reviewed.
- [ ] Player kick rate reviewed.
- [ ] Developer Product receipt failures reviewed.
- [ ] Average session length reviewed.
- [ ] Concurrent player count reviewed.
- [ ] Mobile performance reports reviewed.
- [ ] Alert thresholds and owners reviewed.
- [ ] Current production version recorded.

## 2. Economy monitoring

Track by day and release version. For each metric record source, interval, owner, and alert threshold:

```text
Metric:
Source:
Aggregation interval:
Owner:
Alert threshold:
Retention:
```

- [ ] Coins generated per player.
- [ ] Coins spent per player.
- [ ] Inventory growth.
- [ ] Common auto-sell volume.
- [ ] Pedestal income by phase.
- [ ] Steal attempts and successful steals.
- [ ] Shield Lock usage.
- [ ] Rarity distribution.
- [ ] Mutation distribution.
- [ ] Highest-value relics.
- [ ] Suspicious coin or inventory jumps.

Expected RNG reference:

```text
Common: 60%
Uncommon: 25%
Rare: 10%
Legendary: 4%
Mythic: 1%

Normal: 80%
Shiny: 12%
Giant: 5%
Corrupted: 2%
Solar: 0.8%
Eclipse: 0.2%
```

Do not rebalance from a small sample. Confirm the sample size, time window, and server version first.

## 3. Security monitoring

- [ ] Remote spam patterns reviewed.
- [ ] Invalid payload counts reviewed.
- [ ] Out-of-range action attempts reviewed.
- [ ] Impossible phase actions reviewed.
- [ ] Duplicate receipt attempts reviewed.
- [ ] Suspicious ownership transfers reviewed.
- [ ] Client-reported values ignored by server.
- [ ] No sensitive data appears in logs.

## 4. Incident severity

### Critical

Data loss, duplicate paid rewards, active exploit, or widespread service failure.

Action:

1. Disable affected feature or monetization path.
2. Stop publishing changes.
3. Preserve logs and affected release metadata.
4. Roll back to the last known-good version.
5. Do not mutate or delete DataStore data without a verified repair plan.
6. Notify the release owner.

### High

Major gameplay blocker, frequent kicks, severe performance regression, or broken progression.

Action:

1. Reproduce on the recorded version.
2. Disable the smallest affected feature.
3. Prepare a hotfix branch.
4. Test Phase 6 checks and multiplayer flows.
5. Publish only after approval.

### Medium

Non-critical UI issue, balance drift, or isolated gameplay defect.

Action:

1. Record reproduction steps.
2. Add a regression test.
3. Fix in the next planned release.

### Low

Cosmetic issue or minor polish gap.

Action:

1. Add to backlog.
2. Avoid emergency publish.

## 5. Hotfix procedure

1. Record incident ID, place version, commit SHA, and UTC timestamp.
2. Reproduce in a private test place.
3. Create a hotfix branch.
4. Add a minimal regression check.
5. Run `rojo build default.project.json`.
6. Run Phase 1–6 self-checks in Playtest.
7. Run 4-player smoke test for gameplay changes.
8. Review security-sensitive changes.
9. Publish the hotfix.
10. Monitor the first sessions.
11. Document the root cause and prevention.

## 6. Data incident rules

- [ ] Never replace failed loads with an empty production profile.
- [ ] Never mass-edit DataStore data without a verified backup/repair plan.
- [ ] Never process a receipt outside `ProcessReceipt`.
- [ ] Keep schema migrations versioned and reversible where possible.
- [ ] Record migration counts and failures.
- [ ] Pause migrations when error rates exceed the release threshold.

## 7. Release cadence

- [ ] Daily health review during soft launch.
- [ ] Weekly economy review after stabilization.
- [ ] Monthly security and dependency review.
- [ ] Review every Roblox platform/API change before adoption.
- [ ] Re-run the release checklist for every production publish.

## 8. Metrics and retention

Track trends, not isolated values:

- [ ] D1 retention.
- [ ] D7 retention.
- [ ] Average session duration.
- [ ] Sessions per player.
- [ ] Dig actions per session.
- [ ] Relics found per session.
- [ ] Nightfall participation.
- [ ] Steal participation.
- [ ] Relic Index completion.
- [ ] Monetization conversion and refund signals.

Use aggregated, minimal data. Avoid collecting unnecessary personal information.

## 9. Privacy and data retention

- [ ] Logged data is limited to gameplay/operational needs.
- [ ] No credentials, tokens, or unnecessary personal data are logged.
- [ ] Retention period is documented.
- [ ] Access to operational logs is restricted.
- [ ] Data deletion/request handling owner is assigned.

## 10. Escalation path

```text
Incident channel:
Critical response owner:
High response owner:
Monetization disable authority:
Rollback approver:
Target Critical response time:
Target High response time:
```

## 11. Operations sign-off

- [ ] Monitoring owner assigned.
- [ ] Incident channel/process documented.
- [ ] Rollback owner assigned.
- [ ] Current known-good version recorded.
- [ ] Current DataStore schema recorded.
- [ ] On-call escalation path tested.
