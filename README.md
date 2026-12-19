# catshop: from a commit to two running environments

My repository for SE780 CI/CD Basics (KSE, autumn 2026). One small Flask shop (`catshop`) taken
through six labs: a container, a tested and published image, a reusable pipeline, infrastructure as
code, two environments from one artifact, and finally metrics and logs that say how it is doing.
The course's own README, with the lab list and the rules, is in
[`docs/COURSE-README.md`](docs/COURSE-README.md).

## What runs today

Two environments on the course server, behind the course's Caddy:

| | URL | |
|---|---|---|
| integration | https://grizik.tech/alitskevych/integration/ | `/health`, `/ready`, `/version`, `/cats`, `/visits`, `/whoami` |
| prod | https://grizik.tech/alitskevych/prod/ | same routes, own database, own secrets |

`/version` shows the image digest; it is the same in both. `/ready` shows a hash of the
configuration; it differs, because each environment gets its own. `/<env>/metrics/<copy>` is served
to the course's scraper and refused (403) to anyone coming through Caddy.

## The path from a commit to prod (`.github/workflows/lab-05.yml`)

```
push to main (lab-05/**)
  └─ build      one image build, pushed to GHCR as ghcr.io/alitskevych/catshop-labs/lab-05:<sha>
       └─ resolve   the digest is fixed here; everything after deploys image@sha256:…, never a tag
            └─ edge        Terraform, state lab-05-edge: network lab05-edge + the one nginx with the port
                 └─ integration   Terraform, state lab-05-integration; then checks /version == that digest
                      └─ prod     environment "prod": waits for my approval, then the same Terraform
                                  with prod's secrets; state lab-05-prod
```

A pull request runs build and the three plans, and applies nothing. Credentials are minted per
run: GHCR with `GITHUB_TOKEN`, the course server with an OIDC-signed certificate
(`catshop-cert`); no long-lived key is stored anywhere. `DB_PASSWORD` and `APP_SECRET` are
GitHub Environment secrets, different for `integration` and `prod`; the Terraform code is the same.

```
internet → Caddy (strips /alitskevych, sets X-Forwarded-For) → lab05-edge nginx
                                                                ├─ /integration/ → lab05-integration-proxy → app-0, app-1 → db
                                                                └─ /prod/        → lab05-prod-proxy        → app-0, app-1 → db
course scraper (loopback, no X-Forwarded-For) → lab05-edge → /<env>/metrics/<copy> → that one copy
```

## Where things live

| | |
|---|---|
| application | `lab-05/app/` (Flask, `prometheus_client`, JSON logs) |
| one environment, as a module | `lab-05/modules/stack/` (db, N app copies, proxy; nginx config generated from the copy list) |
| the two environments | `lab-05/envs/integration`, `lab-05/envs/prod` (same module, different `terraform.tfvars`) |
| the front door | `lab-05/edge/` |
| Terraform state | the course's HTTP backend, `/tfstate/alitskevych/lab-05-{edge,integration,prod}`, with locking. Never in the repository |
| PromQL I use | `lab-06/QUERIES.md` |
| earlier labs | `lab-01` … `lab-04`, each with its own workflow in `.github/workflows/` |

## Run it locally

```sh
cd lab-05/app
docker build -t catshop:local .
docker run --rm -p 127.0.0.1:8086:8080 -e APP_ENV=local catshop:local   # no DATABASE_URL: /visits uses a file
curl -i localhost:8086/cats ; curl localhost:8086/metrics
```

With a database, `lab-01/compose.yaml` brings up the lab 1 version with Postgres. `lab-06/obs/` is a
local VictoriaMetrics and Grafana (`docker compose up`).

## Deploy again

Push a change under `lab-05/` to `main`, or re-run the latest `lab 5` workflow run in Actions; then
approve `prod` when it asks. If the course server has reclaimed the space (48 hours idle), the same
run rebuilds it: edge first, then the environments.

## What is missing

- The lab 5 pipeline builds but does not run tests; the tested pipeline is labs 2–3 (`_build-and-test.yml`).
- No `workflow_dispatch` on the deploy workflow: a redeploy is a push or a re-run.
- Logs stay in the containers' stdout; nothing ships them, so they are gone with the container.
- No alerting: the platform collects, nobody is paged.
- Saturation is not measured beyond the library's `process_*` metrics (memory, CPU, open files).
- The pipeline does not run a second, empty `terraform plan` after apply to prove nothing drifted.
