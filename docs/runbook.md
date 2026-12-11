# Runbook: sample-app availability alert

**Applies to:** high error rate or failed readiness checks on `sample-app`.

## 1. Assess (first 5 minutes)

1. Acknowledge the alert and note the start time.
2. Check scope: one pod, one AZ, or the whole service?
3. Check what changed recently: deployments, config, infrastructure changes (see recent merged PRs and pipeline runs).

## 2. Triage commands

```bash
kubectl get pods -l app.kubernetes.io/name=sample-app -o wide
kubectl describe pod <pod-name>
kubectl logs <pod-name> --previous
kubectl rollout status deployment/<release>-sample-app
kubectl get events --sort-by=.lastTimestamp | tail -20
```

## 3. Mitigate (restore service first, find root cause later)

| Symptom | Likely cause | Action |
|---|---|---|
| Errors began right after a release | Bad change | `helm rollback <release>` or switch traffic back to the previous blue/green release |
| Pods in `CrashLoopBackOff` | App or config error | Check logs; roll back the change |
| Pods `Pending` | No capacity | Check node capacity and resource requests; scale the node group |
| One AZ failing | AZ issue | Confirm pods run in healthy AZs; cordon affected nodes |

## 4. Communicate

- Post status in the incident channel at the start and every 30 minutes.
- Tell stakeholders the impact, current action, and next update time.

## 5. Close out

- Confirm SLIs have recovered for at least 30 minutes.
- Schedule a blameless postmortem within 5 working days using [postmortem-template.md](postmortem-template.md).
