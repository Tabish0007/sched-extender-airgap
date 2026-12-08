Air-Gapped Scheduler Extender

<img src="https://img.shields.io/badge/Kubernetes-Legacy-blue" alt="Kubernetes">
<img src="https://img.shields.io/badge/Helm-v3-orange" alt="Helm">
<img src="https://img.shields.io/badge/Docker-ready-blue" alt="Docker">
<img src="https://img.shields.io/badge/kind-tested-green" alt="Kind">
<img src="https://img.shields.io/badge/License-MIT-lightgrey" alt="License">

Deploying workloads to air-gapped sites requires eliminating all external dependencies. This repository takes a legacy production chart and hardens it. The original chart failed offline. It downloaded scripts from GitHub at runtime, relied on public Helm repositories, and used a deprecated scheduler API schema.

Architecture

```mermaid
flowchart LR
    A[kube-scheduler] -->|POST /filter| B[sched-extender]
    B -->|Returns valid nodes| A
    A -->|Binds Pod| C[Worker Node]
```

The scheduler calls the extender over the cluster network. The extender filters nodes based on custom logic and returns the valid candidates to the scheduler.

The Version Reality Check

I pinned the test cluster to Kubernetes v1.32.0. This version is end of life. I used it because newer kind images failed to initialize the control plane on my local machine due to a kubeadm timeout bug. For a production deployment, you should target a supported Kubernetes release.

The original chart used the outdated v1beta3 scheduler configuration. Kubernetes deprecated this schema in v1.30. When you nest the extenders field under profiles in the current v1 schema, the scheduler fails with a strict decoding error.

Patching the static kube-scheduler pod in kind also failed. The kubelet cache refused to reload the modified manifest. I bypassed this by running a second kube-scheduler Deployment with its own config and leader election disabled.

Repository Contents

File Description
REVIEW.md The security and reliability audit. Each defect includes the exact commit that fixes it.
DESIGN.md The initial architectural plan and constraints.
scripts/bundle.sh Builds a transferable tarball and verifies it with SHA256 checksums.
proof/01-offline-install.txt Terminal transcript showing the offline installation.
proof/03-scheduler-extender-proof.txt Terminal transcript showing the custom gpu-scheduler calling the extender to schedule a pod.
proof/02-scheduler-wiring-NOTES.md Notes on working around Kubelet static-pod caching and the API schema regressions.

Run It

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
```

What I'd Do Next

1. Update the kind configuration and test suite to target a supported Kubernetes release.
2. Implement mTLS for the extender API to protect scheduler traffic beyond the cluster boundary.
3. Package the extender as a Native Kubernetes Scheduler Framework Plugin instead of an external HTTP extender to improve performance and reduce network overhead.