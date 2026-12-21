# Coverage

Which cozystack features are tested on NixOS. The goal is every row
"suite" ([SPEC](https://github.com/external-systems/nixos-cozystack/blob/main/SPEC.md) S13).

States:

- **suite**: a hermetic VM suite in this repo checks it on every release.
- **probe**: it worked once in a run by hand; the date is given.
- **untested**: nobody ran it on NixOS.
- **cannot**: it cannot work on this variant or on NixOS; the reason is given.

No suite exists yet: the first ones are milestone 1 of the
[roadmap](roadmap.md). Probes ran on 2026-12-19 and 2026-12-20 with
cozystack v1.8.0 and k3s 1.36.

## Platform

| Feature | `isp-hosted-slim` | `isp-full-generic` |
|---|---|---|
| Install with the internet | probe | probe |
| Install air-gapped | probe | untested |
| Every HelmRelease ready | probe, 22 of 22 | probe, 98 of 98 |
| Tenants through the API | probe | probe |
| Tenant isolation, both directions | probe | probe |
| Nested tenants | probe | untested |
| Dashboard and the API server | untested | untested |
| Upgrade from the release before | untested | untested |

## Apps

In the order the suites will take them.

| Feature | `isp-hosted-slim` | `isp-full-generic` |
|---|---|---|
| Postgres | untested | probe, two replicas on DRBD |
| Other databases (MySQL, Redis, ClickHouse, Kafka, ...) | untested | untested |
| Kubernetes clusters for tenants | cannot: needs virtual machines | untested |
| Virtual machine, disk | cannot: the chart refuses `iaas` | probe |
| Live migration | cannot | probe |
| Private network (`VirtualPrivateCloud`) | cannot | probe |
| Object storage (SeaweedFS) | untested | untested |
| Monitoring | untested | untested |
| Backups | untested | untested |

## Network

| Feature | `isp-hosted-slim` | `isp-full-generic` |
|---|---|---|
| LoadBalancer address over BGP, two paths | the cluster's own | probe, TCP and UDP |
| Dual-stack | the cluster's own; probe on a dual-stack Cilium | cannot: IPv4 only by design |
| East-west encryption | the cluster's own | untested |

## Distribution

| Distribution | `isp-hosted-slim` | `isp-full-generic` |
|---|---|---|
| k3s | probe | probe |
| RKE2 | untested | untested |
| nixpkgs `services.kubernetes` | untested | untested |

## Storage of the full variant

| Pool | State |
|---|---|
| LVM thin | probe |
| ZFS | untested |
