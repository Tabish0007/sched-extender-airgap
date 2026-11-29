# Questions I would have asked before starting

1. **Registry auth model.** Anonymous pull, or imagePullSecrets issued by the
   site security team? Assumption: anonymous pull on a trusted internal
   registry; chart supports imagePullSecrets if that changes.
2. **Who owns CoreDNS sizing?** Is the CoreDNS memory fix mine or the platform
   team's? Assumption: I flag it as prevention; the platform owner changes it.
3. **Is the transfer medium one-way?** If nothing may leave the site, rollback
   artifacts must be pre-staged. Assumption: one-way in; N-1 carried on the
   same medium.
4. **Who approves rollback?** On-call's authority, or change board? Assumption:
   on-call may roll back immediately; change board notified after.
5. **Which Kubernetes minor will the site run?** The extenders schema changed
   between 1.31 and 1.32; pinning it up front would have saved time on the
   scheduler proof.
