# Lab 6: three questions, asked of the course platform

Asked at `https://grizik.tech/obs/vmui/` on 2026-12-19 around 17:10 UTC, after about ten minutes
of light traffic I generated on both environments through the public URLs (~1.6 req/s each, the
same mix of routes, plus `/cats?page=abc` every 15th round for a deliberate 500 and `/nope` every
20th for a 404). The image is the same in both: `sha256:9aede319…`. Every query sums over `copy`,
because each copy is its own target and counts only its own requests.

## 1. Error rate, by environment

```promql
sum by (env) (rate(app_errors_total{student="alitskevych"}[5m]))
  /
sum by (env) (rate(app_requests_total{student="alitskevych"}[5m]))
```

| env | answer |
|---|---|
| integration | 0.0102 (1.0%) |
| prod | 0.0097 (1.0%) |

Both are my own deliberate `500`s on `/cats?page=abc`, about one request in a hundred. The `404`s
on `/nope` are in the denominator and not in the numerator: a wrong URL is the caller's mistake, not
an error of this service.

## 2. p95 latency, from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="alitskevych"}[5m])))
```

| env | p95 | p50 (same query with 0.50) |
|---|---|---|
| integration | 50.3 ms | 0.47 ms |
| prod | 27.8 ms | 0.48 ms |

Is integration really twice as slow? Mostly not. The buckets over the same five minutes
(`sum by (env, le) (increase(app_request_seconds_bucket{…}[5m]))`):

| le | ≤0.25 ms | ≤0.5 | ≤1 | ≤2.5 | ≤5 | ≤10 | ≤25 | ≤100 | all |
|---|---|---|---|---|---|---|---|---|---|
| integration | 33 | 275 | 320 | 341 | 349 | 349 | 456 | 487 | 491 |
| prod | 28 | 260 | 318 | 332 | 340 | 342 | 451 | 474 | 475 |

The 95th request falls just past 25 ms in both, into the 25–100 ms bucket, which is 75 ms wide.
`histogram_quantile` draws a straight line inside that bucket: integration's 95th request is 10 of
31 into it (50 ms), prod's is barely in (28 ms). What is real is smaller: 35 of 491 integration
requests took over 25 ms against 24 of 475 in prod. The gap between the two p95 numbers is mostly
the width of one bucket.

It also shows my boundaries were chosen on the wrong machine. On my laptop the database routes took
5–7 ms, so I put boundaries at 5, 7.5 and 10 ms; on the course server they take 10–25 ms, the
5–10 ms buckets are almost empty, and there is nothing between 25 and 100 ms. A 50 ms boundary is
the change I would make next.

## 3. My own: how long has each environment's code been running?

```promql
time() - max by (env) (process_start_time_seconds{student="alitskevych"})
```

| env | answer |
|---|---|
| integration | 553 s |
| prod | 298 s |

Same digest, same traffic, different answer, and the difference is the pipeline itself: prod only
starts after integration has deployed, answered with the right digest, and I approved it. In the run
([50514154202](https://github.com/alitskevych/catshop-labs/actions/runs/50514154202)) the integration job
ended at 17:00:26 and prod started at 17:03:49: 3 min 23 s of the ~4 min gap is the approval
waiting for me. `max` and not `min`, so that the
newest copy decides: if one copy restarts on its own, the environment shows as recently restarted.
