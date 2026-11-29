# Release & rollback plan — sched-extender 1.1 (air-gapped site)

## Delivery
1. Connected side: `./scripts/bundle.sh` produces `dist/bundle.tar.gz`
   containing the chart tgz, the extender image tar, and SHA256SUMS.
2. Transfer per site security policy (customer chooses the medium).
3. Receiving side: `./scripts/bundle.sh verify` checks SHA256SUMS; push the
   image to the site registry address the security team chose; `helm install`
   the tgz.
4. Upgrade: `helm upgrade --install sched-extender <tgz> --atomic --wait -n <ns>`.

## Rollback
Triggers: extender error rate above agreed threshold, scheduling failures,
any DNS errors attributable to the extender.
Mechanics: `helm rollback sched-extender <prior-rev>`; image tag pinned and
retained in the registry; config rollback via git revert of the values overlay.
**N-1 image and chart are always retained in the registry and on the transfer
medium.** If genuinely absent: disable the extender in the scheduler config
(fail-open) and restore CoreDNS from its own prior known-good config. Pre-agree
this fallback in the change record.

## Change-board pack
- What changes: diff of chart + values + image tag 1.0.0 -> 1.1.
- Risk: extender in the scheduling hot path; mitigations: fail-open, 5s
  timeout, probes. Replica count currently 1 (flagged in REVIEW.md item 8);
  scale to 2 before production.
- Test evidence: offline kind proof (egress blocked, local registry, extender
  serves /filter; transcript in proof/01-offline-install.txt), rendered/ diff.
- Rollback: as above, including N-1 retention and the no-local-artifact fallback.
- Open gap: scheduler -> extender call not completed in the assessment time box
  (proof/02-scheduler-wiring-NOTES.md). Must be closed before 1.1 ships.
- Window/comms: agreed with site ops; announce start and end.
