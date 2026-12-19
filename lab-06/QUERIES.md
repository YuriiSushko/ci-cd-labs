Course VictoriaMetrics · 2026-12-19 08:34:02–08:39:02 UTC

## Error rate

```promql
sum by (env) (
  rate(app_errors_total{student="YuriiSushko"}[5m])
)
```

integration 0.00667 errors/s | prod 0 errors/s

## P95 latency

```promql
histogram_quantile(0.95,
  sum by (le, env) (
    rate(app_request_seconds_bucket{student="YuriiSushko"}[5m])
  )
)
```

integration 3.533 ms | prod 0.858 ms

## Successful GET /cats requests

```promql
sum by (env) (
  increase(app_requests_total{student="YuriiSushko",route="/cats",status="200"}[5m])
)
```

integration 20 | prod 8
