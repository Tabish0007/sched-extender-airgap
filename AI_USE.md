# AI use disclosure

I used an AI assistant (Claude) to draft DESIGN.md, INCIDENT_REVIEW.md,
RELEASE_PLAN.md, REVIEW.md, SECRETS.md, QUESTIONS.md, the corrected chart
templates, the Dockerfile, and scripts/bundle.sh. I read every artifact and
adapted it to my environment. I personally:

- created the kind cluster, the local registry, and blocked the container
  path from the internet;
- built the image and loaded it via `kind load`;
- installed the chart with `helm install` and verified the pod stays Running;
- port-forwarded the service and confirmed `/filter` and `/` responses
  (transcript: proof/01-offline-install.txt);
- ran `helm template`, committed rendered/, and built/verified the bundle;
- debugged the scheduler wiring myself (static-pod manifest, second scheduler
  deployment) and wrote proof/02-scheduler-wiring-NOTES.md based on what I
  observed, not what the assistant predicted.

The AI did not run anything against the cluster on my behalf. No production
or customer data was involved. Where the assistant's draft did not match my
setup (kind resource contention, kube-scheduler schema on v1.32, kubelet
static-pod cache), I changed the work and recorded the actual behavior.
