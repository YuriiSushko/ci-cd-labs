Draft

## Error rate

```promql
sum by (env) (
  rate(app_errors_total{student="YuriiSushko"}[5m])
)
```

integration _ errors/s | prod _ errors/s

## P95 latency

```promql
histogram_quantile(0.95,
  sum by (le, env) (
    rate(app_request_seconds_bucket{student="YuriiSushko"}[5m])
  )
)
```

integration _ ms | prod _ ms

## Successful GET /cats requests

```promql
sum by (env) (
  increase(app_requests_total{student="YuriiSushko",route="/cats",status="200"}[5m])
)
```

integration _ | prod _
