# Admin secret

The chart expects a Secret named `<release>-sched-extender-admin` with key
`token`. For a release named `sched-extender`, that is
`sched-extender-sched-extender-admin`. Create it out-of-band; never commit it.

    kubectl -n <ns> create secret generic sched-extender-sched-extender-admin \
      --from-literal=token="$(openssl rand -hex 32)"

In production, source this from the site's secret store. The original chart
shipped `changeme-42` in plaintext in values.yaml.
