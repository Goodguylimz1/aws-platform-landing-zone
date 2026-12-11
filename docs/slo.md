# Service Level Objectives: sample-app

These SLOs describe how reliability would be measured for the sample workload deployed by `helm/sample-app`. The numbers are illustrative defaults to show the method, to be replaced with targets agreed with a service's users.

## Service Level Indicators (SLIs)

| SLI | Definition | Measured by |
|---|---|---|
| Availability | Share of requests that return a non-5xx response | Ingress / load balancer metrics |
| Latency | Share of requests served in under 300 ms | Ingress / load balancer metrics |

## Objectives (30-day rolling window)

| SLO | Target | Error budget |
|---|---|---|
| Availability | 99.9% | about 43 minutes of full downtime per 30 days |
| Latency (p95 under 300 ms) | 99% of requests | 1% of requests may be slower |

## Error budget policy

- **Budget remaining above 50%:** ship normally.
- **Budget remaining 10-50%:** prefer smaller, lower-risk changes; review recent incidents.
- **Budget exhausted:** pause feature releases; work only on reliability until the budget recovers.

## Alerting approach

Alert on **burn rate**, not on single failures:

- Fast burn (e.g. 14x budget consumption over 1 hour): page the on-call engineer.
- Slow burn (e.g. 2x over 24 hours): open a ticket for the team.

Every page must link to the runbook in [runbook.md](runbook.md).
