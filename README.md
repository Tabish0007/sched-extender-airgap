# sched-extender-airgap — ENSUC assessment

VP Engineering practical assessment submission. See `BRIEF.pdf` for the task.

## Start here
- **DESIGN.md** — plan, committed before any change.
- **REVIEW.md** — every defect in the handed-over chart, quoted, with the commit that fixed it. `git log` and `git show <sha>` for diffs against the original (`f2861cd`).
- **proof/01-offline-install.txt** — real transcript: kind node Ready, extender pod Running 113m, `/filter` returns correct JSON, no internet.
- **proof/02-scheduler-wiring-NOTES.md** — honest record of what was not completed, why, and the exact next step.
- **INCIDENT_REVIEW.md** — Part B.
- **RELEASE_PLAN.md** — Part C.
- **AI_USE.md** — disclosure.

## Reproduce
    helm template sched-extender chart/sched-extender > rendered/sched-extender.yaml
    ./scripts/bundle.sh          # build dist/bundle.tar.gz
    ./scripts/bundle.sh verify   # sha256 check after transfer
    kind create cluster --name airgap --config kind-config.yaml
    kind load docker-image registry.site.internal:5000/sched-extender:1.0.0 --name airgap
    helm install sched-extender chart/sched-extender
