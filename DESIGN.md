# DESIGN

## Goal
Make the handed-over Helm chart installable and runnable on an air-gapped site
(private registry, no internet), prove it on a local kind cluster with egress
blocked and a real kube-scheduler calling the extender for a GPU pod, and
document the outage and a safe 1.1 release/rollback.

## Plan (8h box)
- Part A (~5h): fix chart; Dockerfile bakes app.py; one bundle script
  (build + verify); kind + local registry with egress blocked; kube-scheduler
  configured to call the extender for a pod requesting example.com/gpu;
  rendered/ = helm template output.
- Part B (~1.5h): INCIDENT_REVIEW.md from incident/ only.
- Part C (~1.5h): RELEASE_PLAN.md (delivery, rollback, change-board pack).
- AI_USE.md at the end.

## Priority if time runs out
Part A offline proof first (highest weight, highest risk). If the scheduler->
extender wiring is incomplete, I stop and write what I'd do next rather than
fake it. Part B and C are prose and are drafted as I go.

## Non-goals
No changes to Chrono. No real GPU logic in the extender (stand-in only).
