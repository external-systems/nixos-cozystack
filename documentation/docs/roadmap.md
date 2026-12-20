# Roadmap

| Step | What | State |
|---|---|---|
| 1 | The repo to the org standard, docs | this pull request |
| 2 | `nixosModules.cozystack`: host requirements per variant, as options | next |
| 3 | Release data for v1.8.0: the hosted-slim set (22 objects) | proven as a probe; to move here |
| 4 | Suite `hosted-slim`: air-gapped, on k3s with Cilium | proven as a probe; to move here |
| 5 | Release data and suite for `isp-full-generic` (106 images) | the lab passed with the internet |
| 6 | A tool that derives a release's image list | planned |
| 7 | RKE2 beside k3s | planned |
| 8 | The findings to cozystack; the module to nixpkgs | planned, [upstreaming](upstreaming.md) |

Open questions:

- Suites on a new cozystack release: by hand, or a scheduled job that
  opens a pull request with the new pins?
- ZFS or LVM thin as the tested storage pool of the full variant.
- A node as border router beside MetalLB: which daemon speaks to which
  peer ([networking](networking.md)).
