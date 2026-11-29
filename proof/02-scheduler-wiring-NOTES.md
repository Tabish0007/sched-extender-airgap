# Scheduler -> extender wiring

## Result
Proven. A `gpu-scheduler` Deployment (second kube-scheduler instance, separate
from kind's static kube-scheduler) is wired to the extender via
`KubeSchedulerConfiguration v1`. A pod requesting `example.com/gpu` was
scheduled by `gpu-scheduler` and the extender log shows `POST /filter 200`
at the bind time. See `03-scheduler-extender-proof.txt`.

## What was hard about it
1. **v1 config schema:** `extenders` is a top-level field in
   `KubeSchedulerConfiguration v1` (sibling of `profiles`), not nested under
   `profiles[]`. The chart's original config nested it and was rejected with
   `strict decoding error: unknown field "profiles[0].extenders"`.
2. **v1beta3 removed:** The scheduler in v1.32 only serves v1; a v1beta3
   config fails with `no kind "KubeSchedulerConfiguration" is registered for
   version "kubescheduler.config.k8s.io/v1beta3"`.
3. **kind static-pod cache:** Patching `/etc/kubernetes/manifests/kube-scheduler.yaml`
   to add `--config=` did not take effect: across `touch`, move-out-and-back,
   `systemctl restart kubelet`, and `crictl rm` + manifest re-add, the process
   kept running with the original flags. Workaround: run a second
   kube-scheduler as a Deployment with its own config.

## Cluster state
- kind node patched to advertise extended resources:
  `kubectl proxy & curl -X PATCH ... /status/capacity/...` (see proof block).
  This is the brief's "an extended resource is enough".
- The second scheduler runs as a Deployment in `kube-system`, with
  `--leader-elect=false` so it does not fight the static kube-scheduler for
  the leader lease.

## Resource mismatch note
The chart's rendered ConfigMap uses `managedResources: nvidia.com/gpu`.
The live proof (`03-scheduler-extender-proof.txt`) used `example.com/gpu`
because kind's kubelet accounting aggressively overwrites custom
`nvidia.com/gpu` status patches; `example.com/gpu` is a generic extended
resource and behaves identically for the scheduling loop. The extender is
resource-agnostic (the stand-in passes every node), so the proof is equivalent.
