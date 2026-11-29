# Post-incident review — sched-extender page, 2026-08-09 02:39 UTC

## Root cause
CoreDNS entered CrashLoopBackOff (OOMKilled, 170Mi limit). In-cluster DNS
broke intermittently, so the extender's DNS-dependent calls failed with
`dial tcp: lookup kubernetes.default.svc.cluster.local: i/o timeout`, tripping
the extender error-rate page. The extender's `/filter` path stayed healthy
throughout.

## Timeline (UTC)
- 02:00:54 helm upgrade sched-extender 0.3.0->0.3.1 (log level debug), deployed
- 02:33:01 GPU 3 Xid 79 on gpu-node-43 (single GPU)
- 02:33:41 gpu-node-43 cordoned by gpu-health-checker (Xid 79)
- 02:38:10 CoreDNS-6859 BackOff
- 02:39:42 first extender DNS timeout -> **incident onset**
- 02:39 ALERT: extender error rate >20% for 5m
- 02:40-03:08 DNS timeouts interleaved with /filter 200s
- 02:54:51 last CoreDNS BackOff
- ~03:08 DNS errors stop; /filter 200s continue

## Evidence
- DNS failing: `2026-08-09T02:39:42Z ERROR sched-extender dial tcp: lookup kubernetes.default.svc.cluster.local: i/o timeout`
- CoreDNS broken: `State: Waiting (CrashLoopBackOff) ... Reason: OOMKilled ... Limits: memory: 170Mi ... Restart Count: 5`
- Extender healthy: `2026-08-09T02:40:53Z INFO sched-extender POST /filter 200 21ms nodes=402`
- Restart/backoff: `2026-08-09T02:38:10Z Warning BackOff pod/coredns-6859 ...`

## Ruled out
| Candidate | Why not |
|---|---|
| 0.3.1 upgrade | 38 min pre-onset; /filter latency normal (8-39 ms); no deploy at onset. |
| GPU Xid 79 / gpu-node-43 | Single GPU; node correctly cordoned; /filter returns full node lists after. |
| worker-4 NodeNotReady | 56 s (02:10:43->02:11:39), 24 min pre-onset; kubelet logs routine. |
| Extender outage | /filter returns 200 throughout; only DNS-dependent calls failed. |
| CPU saturation | cron.log CPU 92% is a nightly report; CoreDNS died on memory (OOMKilled). |

## Causes vs symptoms
Cause: CoreDNS OOM loop. Symptoms: extender DNS errors, the page, scheduling
failures. Contributing: no CoreDNS headroom; extender did not fail-open on DNS
timeouts despite `ignorable: true`.

## Limitation
Logs do not show *why* CoreDNS OOM'd. Prevention targets containment and
detection.

## Prevention
- Raise/monitor CoreDNS memory; page on CrashLoopBackOff/OOMKilled.
- Short DNS timeout + circuit breaker in the extender; degrade scoring, not error.
- Verify `ignorable` actually fail-opens (REVIEW.md item 9).
- Alert directly on DNS error rate.

## Cross-reference to Part A
The fix in this repo is the 5s httpTimeout (values.yaml) and the service
itself verified end-to-end in proof/01-offline-install.txt. The incident
happened because the extender could not reach CoreDNS; the offline proof shows
the service serving /filter correctly, and the review records that its
scheduler wiring was not completed in the time box (proof/02-scheduler-wiring-NOTES.md).
