# Air-Gapped Scheduler Extender

A production-hardening project for a Kubernetes scheduler extender deployed to an air-gapped (offline) environment.

## Project Overview
This repository demonstrates how to take a broken Helm chart for a scheduler extender and make it safe, reliable, and fully operational in a zero-internet-access environment.

## Key Deliverables
- **`DESIGN.md`** — Initial architectural plan and constraints.
- **`REVIEW.md`** — A security and reliability audit of the original Helm chart. Defects are quoted alongside the commit that fixes them (baseline is preserved at `f2861cd`).
- **`proof/01-offline-install.txt`** — Real transcript showing the offline installation path: local registry, `kind` image load, and the extender pod running successfully for 113+ minutes.
- **`proof/03-scheduler-extender-proof.txt`** — Real transcript proving the scheduler integration: a custom `gpu-scheduler` making `/filter` HTTP calls to the extender to schedule an extended-resource pod.
- **`proof/02-scheduler-wiring-NOTES.md`** — Technical notes on wiring the scheduler, including workarounds for Kubernetes v1.32 API schema changes and kubelet static-pod cache bugs.

## How to Reproduce
```bash
# 1. Build and load the image
helm template sched-extender chart/sched-extender > rendered/sched-extender.yaml
./scripts/bundle.sh
./scripts/bundle.sh verify

# 2. Spin up the offline cluster
kind create cluster --name airgap --config kind-config.yaml
kind load docker-image registry.site.internal:5000/sched-extender:1.0.0 --name airgap

# 3. Deploy
helm install sched-extender chart/sched-extender
