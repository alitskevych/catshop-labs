# Lab 5: what was promoted, and where

One image, built once by run 50509521803 (push of merge commit `2164a76`, PR #5), resolved to:

sha256:5e605590803164789c773e559ec41ab577f5e556584c3be208812f900ee7c9e5

Image: `ghcr.io/alitskevych/catshop-labs/lab-05@sha256:5e605590803164789c773e559ec41ab577f5e556584c3be208812f900ee7c9e5`

Deployments, from the Environments page (same digest in both, `/version` says so):

- integration: https://grizik.tech/alitskevych/integration/ready
- prod: https://grizik.tech/alitskevych/prod/ready

The run that put them there:

https://github.com/alitskevych/catshop-labs/actions/runs/50509521803

Integration deployed at 16:14:50 UTC; prod waited for my approval and deployed 16:17:12–16:17:53 UTC.
