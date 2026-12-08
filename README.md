# Air-Gapped Scheduler Extender

Deploying Kubernetes workloads to air-gapped environments requires removing all external dependencies. This repository takes a broken Helm chart for a custom scheduler extender and turns it into a secure, working deployment.

## The Challenge

The original chart failed immediately in an offline environment. You cannot pull from public GitHub at runtime. You cannot resolve public Helm repositories. The chart had four critical flaws:

1. An `initContainer` downloaded a Python script from a public GitHub repository when the pod started.
2. The `Chart.yaml` listed a dependency on the public `prometheus-community` Helm repository.
3. A plaintext admin token sat in `values.yaml` and telemetry tried to reach an external API.
4. The scheduler configuration used an API schema rejected by Kubernetes v1.32 strict decoding.

## What is Here

| File | Description |
| :--- | :--- |
| `REVIEW.md` | A security and reliability audit. Each defect includes the exact git commit that fixes it. |
| `DESIGN.md` | The initial architectural plan and constraints. |
| `scripts/bundle.sh` | A script that builds a transferable tarball and verifies it with SHA256 checksums. |
| `proof/01-offline-install.txt` | Terminal transcript showing the offline installation. The extender runs for 113 minutes with no internet. |
| `proof/03-scheduler-extender-proof.txt` | Terminal transcript showing the custom `gpu-scheduler` making `/filter` HTTP calls to the extender to schedule a pod requesting an extended resource. |
| `proof/02-scheduler-wiring-NOTES.md` | Notes on working around Kubelet static-pod caching and Kubernetes v1.32 API schema regressions. |

## How to Reproduce

Run these commands to build the image, configure the offline cluster, and deploy the chart.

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
