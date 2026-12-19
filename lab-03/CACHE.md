# Lab 3: what the caches save

Both runs are `pipeline lab-03` on a push to branch `lab-03`, same workflow files.
Before the cold run I deleted every cache in the repository (`gh cache delete --all`).
The warm run only changed this file, which is outside the Docker build context.

Cold run: 86 s — https://github.com/alitskevych/catshop-labs/actions/runs/50498415812
Warm run: 47 s — https://github.com/alitskevych/catshop-labs/actions/runs/50498633321
Saved: 39 s per run, 45% faster (delta -39 s).

## Which cache did the work

| Step | Cold | Warm |
|---|---|---|
| `docker build` + push (layer cache, `type=gha,mode=max`) | 43 s | 7 s — every layer `CACHED`, including `[build 4/4] RUN pip install` |
| `pip install` on the runner (dependency cache, `actions/cache`) | 4 s | 4 s — `Cache restored from key: pip-Linux-py3.12-lab-03-d933ace…` |
| saving the pip cache after the job | 2 s | 0 s — exact hit, nothing to save |

The layer cache did almost all of it: the build stage no longer pulls the full `python:3.12.16-trixie`
image or reinstalls the requirements. Our three packages download in about a second, so the pip
cache barely shows here; it matters when the dependency list grows.

## The key I tried first

`key: pip-Linux`, no hash. After I bumped pytest the run said `Cache hit occurred on the primary key
pip-Linux, not saving cache.` while pip downloaded `pytest-8.3.4` again: a fixed key is never refreshed.
It also collided between the two callers: lab-02 got `Failed to save: Unable to reserve cache with key
pip-Linux, another job may be creating this cache.` The key now holds the OS, the Python version, the lab
folder and `hashFiles` of that lab's requirements, with a `restore-keys` prefix fallback.

## What I did not cache

The image itself. Later jobs get it from GHCR by digest: a cache can be evicted without an error,
and a deploy that silently gets nothing (or something old) is worse than a slow one.
