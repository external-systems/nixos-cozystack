# SPEC

The contract of this repo. Every change is checked against it. A change
that breaks a decision changes this file in the same pull request and
says why.

Agreed with the owner on 2026-12-21, in three rounds of questions.
Cozystack facts are read from the source at v1.8.0.

## Mission

Cozystack is a first-class citizen on NixOS:

- **It just works.** A variant as cozystack ships it runs on NixOS with
  little configuration.
- **It is proven.** Every supported variant and every cozystack feature
  is tested in hermetic NixOS VM tests, with no internet.
- **It bends.** A user can change what cozystack lets them change, and
  can bring their own cluster and network on the hosted variants.
- **It goes upstream.** The module to nixpkgs, the tests and a docs
  page to cozystack, the clan service to clan.

## Scope

### S1. Variants

| Tier | Variants | Promise |
|---|---|---|
| 1 | `isp-hosted-slim`, `isp-full-generic` | module support; the full set of suites on every release |
| 2 | `isp-hosted`, `isp-slim-generic` | module support; one smaller suite |
| out | `isp-full`, `isp-slim` | built for Talos; not NixOS |

### S2. A variant is never bent

The repo's promise is "the variant as cozystack ships it works on
NixOS". It does not make a variant into something else.

- `isp-full-generic` is IPv4 only by cozystack's design. A dual-stack
  full variant is a probe and a proposal to cozystack, never a
  supported mode here.
- Virtual machines and private networks (the `iaas` bundle) exist only
  on the full variants: the chart refuses them elsewhere. A user who
  needs their own CNI (dual-stack, Cluster Mesh, BGP of their own)
  uses a hosted variant and has no cozystack virtual machines.

### S3. Kubernetes distributions

| Tier | Distribution | State |
|---|---|---|
| supported | k3s | first; every probe ran on it |
| supported | RKE2 | second |
| experimental | upstream Kubernetes through nixpkgs' `services.kubernetes` | a probe; supported only once a suite passes |

kubeadm is out: nixpkgs has no path for it.

### S4. The module does not create the cluster

`services.cozystack` prepares a node and installs cozystack on a
cluster that a distribution module creates. It reads that module's
settings and fails the build when they do not fit the variant (S9).

### S5. Out of the module

- **Tenants and apps.** They are cluster data: day-2 GitOps. The module
  stops at the operator, the platform Package and its settings.
- **Disks.** The module never creates, formats or wipes a disk or a
  storage pool. It prepares the host for LINSTOR; the user creates the
  pool as cozystack's docs say.
- **Edge, BGP, NAT64.** Choices of a site. The repo holds tested
  recipes; the module does not configure them.
- **Clan.** The clan service lives in external-systems/clanServices.

## The module

### S6. Two install modes

| Mode | Who applies the operator and the platform Package |
|---|---|
| managed (default) | NixOS, through the distribution's manifest directory |
| host only | the user, with day-2 GitOps; the repo publishes the rendered manifests as a package |

In managed mode exactly one node carries the install. Every other node
carries only the host side.

### S7. Options

- A few typed options: the variant, the install mode, the published
  host name, the address ranges.
- One free-form `settings` that passes into the platform Package.
- One free-form `components.<name>.values` for overrides of a
  component's chart.

The repo tests the defaults. A changed setting is the user's to test,
and the docs say so.

### S8. Offline is a feature

An `offline` option runs a small registry on the installing node,
filled from the Nix store, and points containerd's mirrors and the
operator at it. Off by default. The VM suites use this same option, so
they test what a user gets.

### S9. Host checks

The module checks the host. No switch turns the checks off; a single
one is overridden in the normal NixOS way.

| Kind | When | Examples |
|---|---|---|
| error | the variant cannot work | a generic variant while the distribution still runs its own CNI or kube-proxy; the full variant with neither LVM nor ZFS enabled; a wrong cluster domain; managed mode on a distribution the module does not know |
| warning | it may hurt but can be meant | the NixOS firewall on without the needed ports; a kernel older than the tested one |

### S10. nixpkgs shape from the first line

- The module's core uses only nixpkgs: no flake-only input, no option
  of the org's tooling.
- Options follow nixpkgs conventions: `enable`, `package`, typed
  settings, descriptions.
- Release data is an input to the module, not part of it.

## Releases

### S11. One cozystack release per repo version

A repo version supports exactly one cozystack minor release, the
newest. Older releases stay reachable through older tags. A scheduled
job opens a pull request with new pins when cozystack tags a release.

### S12. Release data

Per release and variant: the manifests and every image by digest, as
fixed-output fetches. A tool derives the list from the release. A
`sets` option lets a user add the images of their own apps.

## Tests

### S13. Suites test features, not only the install

Hermetic, air-gapped, one feature group per file. A tier 1 suite
passes only when all of this holds:

- every HelmRelease is ready,
- two tenants exist and cannot reach each other,
- a managed Postgres runs,
- full variant: a virtual machine boots and live-migrates, a private
  network attaches, a LoadBalancer address answers over BGP.

The goal in time is every cozystack feature. The
[coverage table](documentation/docs/coverage.md) lists each one with
its state: tested, untested, or cannot work on NixOS.

### S14. Where suites run

The org standard holds until the tests are handed to cozystack: suites
never run in CI or `checks`. They run with `vm-test --remote` on the
org's builder, and each pull request records the result. CI keeps the
cheap checks: the module evaluates for every variant, and every host
check fires when it should.

### S15. Real hardware

Bare-metal runs happen on rented servers, never on the org's builder.
The full variant loads DRBD and Open vSwitch into the host kernel and
takes over the network.

## Layout

### S16. The tree mirrors where each part goes

| Path | Holds | Goes to |
|---|---|---|
| `SPEC.md` | this file | stays |
| `nixos/modules/cozystack/` | the module | nixpkgs |
| `nixos/tests/` | one small test without big downloads | nixpkgs |
| `pkgs/` | cozystack's command-line tools, the pin tool | nixpkgs |
| `releases/<version>/` | manifests and image pins per variant | stays, or cozystack |
| `vm-tests/` | the hermetic suites | cozystack's CI |
| `documentation/` | docs and slides | a NixOS page for cozystack's docs |

## Order of work

### S17. Milestones

1. `isp-hosted-slim` on k3s, offline, with the suites that fit it. It
   builds every shared part: the module, offline mode, release data,
   the suite frame.
2. `isp-full-generic` on k3s, offline.
3. A bare-metal run on two rented servers.
4. RKE2.
5. The tier 2 variants.
6. The upstream Kubernetes probe.

### S18. Upstream

| Part | Target | When |
|---|---|---|
| the module, a small test, the tools | nixpkgs | once the module exists and three releases passed |
| a NixOS docs page, the VM test job, findings as issues | cozystack | after milestone 2; no contact before, the plan is in [upstreaming](documentation/docs/upstreaming.md) |
| the clan service | clan-community first | once it is used on a real fleet |

Cozystack is never patched or forked here.
