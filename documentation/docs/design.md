# Design

## Layers

| Layer | Where | Owns |
|---|---|---|
| NixOS module `services.cozystack` | this repo, later nixpkgs | the host side of a node, the install of the operator and the platform Package |
| Release data | this repo | per cozystack release: images and the packages artifact, by digest |
| VM tests | this repo, later cozystack's CI | one hermetic suite per variant |
| Clan service | external-systems/clanServices | roles, which machine installs, addresses from the fleet |

The module does not create the Kubernetes cluster. It configures a node
of a cluster that a distribution module (k3s first) creates, and it
checks that the cluster's settings fit the variant.

## Variants

Cozystack's variants differ in who owns the network.

| Variant | CNI owner | Use | State here |
|---|---|---|---|
| `isp-hosted`, `isp-hosted-slim` | the cluster's operator | cloud VMs, on a cluster with its own Cilium | `isp-hosted-slim` proven |
| `isp-full-generic` | cozystack (Kube-OVN and Cilium) | bare metal: virtual machines, private networks | proven |
| `isp-slim-generic` | cozystack (Cilium) | a subset of the full variant | expected to work, not run |
| `isp-full`, `isp-slim` | cozystack, on Talos | not NixOS | out of scope |

## Kubernetes distribution

- **k3s first.** Every probe ran on it, cozystack tests it, and
  nixpkgs' k3s module has what an install needs: image preload,
  manifests, registry mirrors.
- **RKE2 second.** Same family; mostly other paths.
- **Upstream Kubernetes later.** nixpkgs has no kubeadm path; that is a
  project of its own.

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
