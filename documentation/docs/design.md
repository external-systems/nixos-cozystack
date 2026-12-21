# Design

The decisions are in
[SPEC.md](https://github.com/external-systems/nixos-cozystack/blob/main/SPEC.md).
This page explains them.

## Layers

| Layer | Where | Owns |
|---|---|---|
| NixOS module `services.cozystack` | `nixos/modules/cozystack/`, later nixpkgs | the host side of a node, the install of the operator and the platform Package, offline mode, host checks |
| Release data | `releases/<version>/` | per cozystack release: manifests and images, by digest |
| VM suites | `vm-tests/`, later cozystack's CI | hermetic tests of each variant and feature |
| Clan service | external-systems/clanServices | roles, which machine installs, addresses from the fleet |

The module does not create the Kubernetes cluster. It configures a node
of a cluster that a distribution module creates, and it checks that the
cluster's settings fit the variant.

## Variants

Cozystack's variants differ in who owns the network.

| Variant | CNI owner | Virtual machines | Tier | State here |
|---|---|---|---|---|
| `isp-hosted-slim` | the cluster's operator | no | 1 | proven by a probe, also air-gapped |
| `isp-full-generic` | cozystack (Kube-OVN and Cilium) | yes | 1 | proven by a probe |
| `isp-hosted` | the cluster's operator | no | 2 | expected to work, not run |
| `isp-slim-generic` | cozystack (Cilium) | no | 2 | expected to work, not run |
| `isp-full`, `isp-slim` | cozystack, on Talos | | out | not NixOS |

### The choice a user makes

Read from the chart at v1.8.0: the `iaas` bundle (KubeVirt, private
networks) renders only on `isp-full` and `isp-full-generic`. Every
other variant fails the render when it is turned on.

So there are two honest shapes:

| You want | Variant | You give up |
|---|---|---|
| virtual machines, private networks, cozystack out of the box | `isp-full-generic` | your own CNI; IPv6 (the variant is IPv4 only) |
| your own CNI: dual-stack, Cluster Mesh, your own BGP, real client addresses over IPv6 | `isp-hosted-slim` | cozystack's virtual machines and private networks |

The repo supports both and bends neither (SPEC S2).

## Kubernetes distribution

- **k3s first.** Every probe ran on it, cozystack tests it, and
  nixpkgs' k3s module has what an install needs: image preload,
  manifests, registry mirrors.
- **RKE2 second.** Same family; mostly other paths.
- **Upstream Kubernetes, experimental.** nixpkgs has a module for it
  (`services.kubernetes`) and no kubeadm path. It is probed after the
  first two and becomes supported only once a suite passes.

The host requirements are nearly the same for every distribution. Only
the containerd drop-in path differs.

## What the cluster must be for a generic variant

Read from cozystack's docs and confirmed by the full-variant run:

- Kubernetes 1.33 or newer, cluster domain `cozy.local`.
- No CNI, no kube-proxy, no ingress controller, no storage provisioner
  from the distribution.
- The pod and Service ranges of the cluster are passed to the platform
  Package.

For a hosted variant the cluster keeps its own CNI. Cozystack's tenant
isolation needs Cilium there: its tenant chart writes Cilium policies,
and only if Cilium's kinds exist when a tenant is made.

The module turns these into [host checks](#host-checks).

## How cozystack installs

Read from the source at v1.8.0:

1. One operator Deployment and its CRDs are applied.
2. The operator installs Flux and one `OCIRepository` that holds every
   chart (`--platform-source-url`).
3. A `Package` named `cozystack.cozystack-platform` with a `variant`
   starts the rest: the operator writes one Flux `HelmRelease` per
   component.
4. Tenants and apps are objects of cozystack's own API, each stored as
   a `HelmRelease`.

So an install is three inputs: the CRDs, the operator manifest and the
platform Package. The module renders them; the release data makes them
work with no internet.

## Install modes

| Mode | For | How |
|---|---|---|
| managed (default) | "it just works" | NixOS puts the three inputs in the distribution's manifest directory, on exactly one node |
| host only | a cluster run with day-2 GitOps | NixOS prepares the node; the user applies the rendered manifests, which the repo publishes as a package |

## The module's options, as planned

A sketch, not final names:

```nix
services.cozystack = {
  enable = true;
  variant = "isp-full-generic";
  install.enable = true; # managed mode, on one node
  offline.enable = false; # a registry from the Nix store
  settings = {}; # free-form, into the platform Package
  components = {}; # free-form, per component chart values
};
```

The repo tests the defaults. A changed `settings` or `components` value
is the user's to test.

## Offline mode

Flux pulls cozystack's charts from a registry, so an install with no
internet always needs one. `offline.enable` runs a small registry on
the installing node, filled from the Nix store, and points containerd's
mirrors and the operator at it. The VM suites use the same option
([testing](testing.md)).

## Host checks

The module reads the node's NixOS configuration and speaks up.

| Kind | When | Examples |
|---|---|---|
| error, the build fails | the variant cannot work | a generic variant while the distribution still runs its own CNI or kube-proxy; the full variant with neither LVM nor ZFS enabled; a wrong cluster domain |
| warning | it may hurt but can be meant | the NixOS firewall on without the needed ports; a kernel older than the tested one |

No switch turns them off. One check is overridden in the normal NixOS
way.

## What the module never does

- Create, format or wipe a disk or a storage pool.
- Create tenants or apps.
- Configure BGP, an edge router or address translation.

## The tree

| Path | Holds | Goes to |
|---|---|---|
| `SPEC.md` | the decisions | stays |
| `nixos/modules/cozystack/` | the module | nixpkgs |
| `nixos/tests/` | one small test without big downloads | nixpkgs |
| `pkgs/` | cozystack's command-line tools, the pin tool | nixpkgs |
| `releases/<version>/` | manifests and image pins per variant | stays, or cozystack |
| `vm-tests/` | the hermetic suites | cozystack's CI |
| `documentation/` | docs and slides | a NixOS page for cozystack's docs |

Upstreaming a part is then a copy, not a rewrite.
