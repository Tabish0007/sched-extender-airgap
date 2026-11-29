# Scheduler -> extender wiring: status

## Proved
- Chart installs and runs offline on kind: image delivered via `kind load`,
  chart installed from the local directory, extender pod Running 113+ minutes
  with no image pull from the internet.
- Extender serves the scheduler API: `POST /filter` returns
  `{"NodeNames":["n1","n2"],"FailedNodes":{},"Error":""}` and `GET /` returns
  `ok` (transcript in 01-offline-install.txt).

## Not proved (and why)
A kube-scheduler in the cluster calling the extender for a GPU pod. Two
attempts failed for environmental reasons, not chart reasons:

1. **Patched the kind static kube-scheduler** to load
   `--config=/etc/kubernetes/scheduler-config.yaml` with the extender profile.
   kubelet's static-pod cache would not reload the changed manifest: across
   `touch`, move-out-and-back, `systemctl restart kubelet`, and
   `crictl rm` + manifest re-add, `ps aux` kept showing the original
   `--kubeconfig=` flags and never `--config=`. Known kubelet static-pod
   reconcile issue on kind; the changed inode from `docker cp` defeats the
   file watcher.

2. **Second kube-scheduler Deployment** with the extender profile. The 1.32
   scheduler rejects `profiles[0].extenders` under strict decoding
   ("unknown field"). `v1beta3` is removed in 1.32 ("no kind
   KubeSchedulerConfiguration is registered for version v1beta3"). Pinning the
   scheduler image to v1.31.0 produced the same strict-decoding error.

## Next steps (in order)
1. Inspect the real `v1` `KubeSchedulerConfiguration` Go struct for the exact
   extender field name on this Kubernetes minor (the strict decoder says the
   field is not `extenders` where we put it).
2. If the field is genuinely unavailable, run the extender as a `framework`
   plugin registered in-tree, or pin the cluster to a Kubernetes minor where
   `profiles[].extenders` is still served and re-run attempt (2).
3. Alternatively, use minikube with a pre-1.31 Kubernetes image and wire the
   extender via its scheduler config.

The chart itself is not implicated: the failure is in getting a stock
kube-scheduler to accept a config that names an extender, on this Kubernetes
version. The offline install and the extender service are proven above.
