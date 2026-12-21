# Roadmap

The order is SPEC S17. Each milestone ends with its suites green on the
org's builder and the [coverage table](coverage.md) updated.

| Milestone | What | State |
|---|---|---|
| 0 | The repo to the org standard; the spec and the docs | done |
| 1 | `isp-hosted-slim` on k3s, offline | next |
| 2 | `isp-full-generic` on k3s, offline | the lab passed with the internet |
| 3 | A bare-metal run on two rented servers | planned |
| 4 | RKE2 beside k3s | planned |
| 5 | The tier 2 variants: `isp-hosted`, `isp-slim-generic` | planned |
| 6 | The upstream Kubernetes probe (`services.kubernetes`) | planned |

## Milestone 1 in parts

It builds every shared part, so it is the largest.

| Part | What |
|---|---|
| 1 | `nixos/modules/cozystack/`: options, the host side of every variant, the host checks; CI checks that each variant evaluates and each check fires |
| 2 | `releases/v1.8.0/`: manifests and the hosted-slim image set (22 objects), moved from the probe |
| 3 | Offline mode: the registry from the Nix store, mirrors, the operator's source |
| 4 | Managed mode on k3s, and the rendered manifests as a package for host-only mode |
| 5 | The suite frame and the first suites: install, tenants and isolation, Postgres |
| 6 | The tool that derives a release's image list |

## After the milestones

- A scheduled job that opens a pull request with new pins when
  cozystack tags a release (SPEC S11).
- More feature suites, in the order of the coverage table.
- Upstream, in the order of [upstreaming](upstreaming.md).

## Open questions

- ZFS as a second tested storage pool of the full variant: after
  milestone 2.
- A declarative storage pool option: not before it has its own test,
  and never one that touches a disk by default.
- A dual-stack full variant: a probe and a question to cozystack, not
  work here.
