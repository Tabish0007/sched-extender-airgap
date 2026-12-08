# Air-Gapped Scheduler Extender

Make a broken Kubernetes scheduler extender safe, reliable, and fully operational in a zero-internet-access environment.

![Kubernetes](https://img.shields.io/badge/Kubernetes-v1.32-blue)
![Helm](https://img.shields.io/badge/Helm-v3-orange)
![Docker](https://img.shields.io/badge/Docker-ready-blue)
![Kind](https://img.shields.io/badge/kind-tested-green)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

Deploying workloads to air-gapped sites requires eliminating all external dependencies. This repository takes a production chart and hardens it. The original chart failed offline. It downloaded scripts from GitHub at runtime, relied on public Helm repositories, and used a deprecated scheduler API schema.

## Architecture

```mermaid
flowchart LR
    A[kube-scheduler] -- POST /filter --> B[sched-extender]
    B -- Returns valid nodes --> A
    A -- Binds Pod --> C[Worker Node]
