# Testing

The goal: every cozystack release is installed in NixOS VMs with no
internet, per variant, and checked end to end.

## Why air-gapped

A NixOS VM test runs in the Nix sandbox: no network. That is also what
makes a result repeatable: the same inputs, by hash.

## The method

Proven on 2026-12-20 for `isp-hosted-slim` v1.8.0: the suite passed in
815 s on a 36-core builder, with 22 of 22 HelmReleases ready, tenants
made through the API and the isolation checks green.

1. **Pin.** Every image and the `cozystack-packages` artifact is listed
   with its digest.
2. **Fetch.** Each one is a fixed-output derivation:
   `skopeo copy --all --preserve-digests docker://<repo>@<digest> dir:$out`.
   Digests are kept, so a registry seeded from the result answers the
   same digests as the origin.
3. **Serve.** One node runs a registry (with a test CA) and pushes the
   fetched objects into it at boot.
4. **Mirror.** Every node's containerd uses that registry as a mirror of
   `ghcr.io`, `quay.io` and `docker.io`.
5. **Point the operator at it.** `--platform-source-url=oci://<registry>/…`
   and `--platform-source-cert-secret`. A node-level mirror is not
   enough here: Flux pulls the artifact from inside its pod.
6. **Install and check** as on a real cluster.

Nothing in cozystack changes for this.

The module's `offline` option does steps 3 to 5 ([design](design.md)).
The suites turn that option on, so they test what a user gets.

## What the suites check

Suites test cozystack's features, not only the install. One feature
group per file. A tier 1 variant passes only when all of this holds
(SPEC S13):

- The platform converges: every HelmRelease ready, every Package ready.
- Tenants through the API; reachability inside a tenant and between
  tenants, both directions.
- A managed Postgres runs.
- Full variant: a virtual machine boots and live-migrates, a private
  network attaches, a LoadBalancer address answers over BGP.
- The suite asserts that it cannot reach the internet.

The goal in time is every cozystack feature: see
[coverage](coverage.md).

## What CI checks instead

Cheap and on every pull request:

- the module evaluates for every variant,
- every host check fires when it should, and stays quiet when it
  should not.

## Real hardware

Bare-metal runs happen on rented servers, never on the org's builder:
the full variant loads DRBD and Open vSwitch into the host kernel and
takes over the network (SPEC S15).

## Cost

| Variant | Objects to fetch | VM memory | A run |
|---|---|---|---|
| `isp-hosted-slim` | 22 | 8 GB and 4 GB | 14 minutes, measured |
| `isp-full-generic` | 106 images and the artifact | 16 GB and 12 GB | about 25 minutes, expected |

VM tests never run in CI or `checks`: they run by hand with `vm-test`,
on local KVM or the org's remote builder.

## Finding the image list of a new release

- Cozystack ships `cozystack-images.txt` with its own images.
- The rest (Flux, cert-manager, operators) is read from a run with the
  internet: every pod's image reference.
- A missing image shows as a pull error that names the reference.

Automating this per release is on the [roadmap](roadmap.md).

## A lab for questions

Beside the suites there is a lab mode: the same VMs with the internet,
kept running, taking commands. The full variant was first brought up
this way. It needs the test driver's state on real disk: the VM disks
of the full variant fill a small runtime tmpfs.
