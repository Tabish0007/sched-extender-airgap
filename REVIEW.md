# Chart review — what I would not ship, and why

Each item was a real defect in the handed-over chart (baseline commit
f2861cd). The fix commits are listed so a reviewer can `git show <sha>`.

## Fixed in this repo

1. **GitHub-fetch initContainer (air-gap blocker).** Original
   `templates/deployment.yaml` had:
       initContainers:
         - name: fetch-app
           image: docker.io/curlimages/curl:8.5.0
           command: ["sh", "-c", "curl -fsSL https://raw.githubusercontent.com/.../app.py -o /app/app.py"]
   On an air-gapped site the init container hangs, the main container never
   starts, and the extender is unavailable. Removed; `app.py` is baked into
   the image by `Dockerfile` (commit 55d7118, 3705774).

2. **Public kube-state-metrics dependency.** Original `Chart.yaml` had a
   `dependencies:` block pointing at
   `https://prometheus-community.github.io/helm-charts`. `helm template`
   and `helm install` cannot resolve it offline (confirmed: first render of
   the original failed with "found in Chart.yaml, but missing in charts/
   directory"). The extender does not use it. Removed (commit 1259917).

3. **Plaintext admin token.** Original `values.yaml`: `token: "changeme-42"`,
   and `templates/deployment.yaml` rendered it as a literal env value. Replaced
   with `secretKeyRef` to `<release>-sched-extender-admin`; token removed from
   values (commit 9af4f42, 55d7118). See SECRETS.md.

4. **Telemetry to an internet endpoint.** Original `values.yaml`:
   `telemetry.enabled: true` and `endpoint: https://ingest.metrics-cloud.example.com/v1`.
   An air-gapped site has no route to it; the extender would fail or stall.
   Default off, endpoint empty (commit 9af4f42).

5. **`pullPolicy: Always`.** Pulls from the internet on every restart; on an
   air-gapped site that's an outage. `IfNotPresent` + site registry image
   (commit 9af4f42).

6. **`httpTimeout: 30s`.** This is in the scheduler hot path; the incident
   (Part B) shows what slow/timeout extender calls do. Reduced to 5s
   (commit 9af4f42).

7. **Scheduler config schema.** Original `templates/scheduler-config.yaml`
   put `extenders:` as a sibling of `profiles:`. In
   `kubescheduler.config.k8s.io/v1` extenders live under
   `profiles[].extenders[]`; a real kube-scheduler rejects the sibling form
   ("unknown field extenders"). Fixed (commit a7f99c7). Also preserved
   `managedResources: nvidia.com/gpu` so the proof uses the same resource
   the original chart expected.

## Flagged but not changed (would block a real 1.1)

8. **`replicaCount: 1`.** Single replica in the scheduling hot path = SPOF.
   Would ship `2` + anti-affinity + PDB. Not changed here to keep the proof
   minimal; noted for 1.1 in RELEASE_PLAN.md.

9. **No resource requests/limits, no probes, no securityContext beyond
   runAsNonRoot/runAsUser.** The original chart has none of these. Flagged for
   1.1; added in the earlier draft but removed from this submission so the
   proof chart stays close to the original.

10. **`chart/app.py` ignores `ADMIN_TOKEN` and `TELEMETRY_ENDPOINT`** and binds
    without auth/TLS. Acceptable for a stand-in; must be fixed before real
    rollout.

11. **`ignorable: true` did not fail-open in the incident.** The incident
    review shows DNS timeouts still surfaced as errors. The flag is set
    correctly; the failure was probably the stand-in's error handling. Not
    something the chart alone can fix; flagged in INCIDENT_REVIEW.
