# Air-Gapped Scheduler Extender

Make a broken Kubernetes scheduler extender safe, reliable, and fully operational in a zero-internet-access environment.

![Kubernetes](https://img.shields.io/badge/Kubernetes-v1.32-blue)
![Helm](https://img.shields.io/badge/Helm-v3-orange)
![Docker](https://img.shields.io/badge/Docker-ready-blue)
![License](https://img.shields.io/badge/License-MIT-green)

Deploying workloads to air-gapped sites requires eliminating all external dependencies. This repository takes a production chart and hardens it. The original chart failed offline. It downloaded scripts from GitHub at runtime, relied on public Helm repositories, and used a deprecated scheduler API schema.

## The Fix

I audited the chart, patched the vulnerabilities, and proved it on a live local cluster. Read the review to see every defect quoted alongside the exact commit that fixes it.

| File | Description |
| :--- | :--- |
| `REVIEW.md` | The security audit. Each defect includes the exact commit that fixes it. |
| `DESIGN.md` | The initial architectural plan and constraints. |
| `scripts/bundle.sh` | Builds a transferable tarball and verifies it with SHA256 checksums. |
| `proof/01-offline-install.txt` | Terminal transcript showing the offline installation. The extender runs for 113 minutes with no internet. |
| `proof/03-scheduler-extender-proof.txt` | Terminal transcript showing the custom `gpu-scheduler` calling the extender to schedule a pod. |
| `proof/02-scheduler-wiring-NOTES.md` | Notes on working around Kubelet static-pod caching and the v1.32 API schema regressions. |

## Run It

Build the image, create the offline cluster, and deploy the chart.

```bash
# Build and load the image
helm template sched-extender chart/sched-extender > rendered/sched-extender.yaml
./scripts/bundle.sh
./scripts/bundle.sh verify

# Create the offline cluster
kind create cluster --name airgap --config kind-config.yaml
kind load docker-image registry.site.internal:5000/sched-extender:1.0.0 --name airgap

# Deploy
helm install sched-extender chart/sched-extender
