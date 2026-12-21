# nixos-cozystack

[![ci](https://img.shields.io/github/actions/workflow/status/external-systems/nixos-cozystack/ci.yml?branch=main&label=ci&logo=github)](https://github.com/external-systems/nixos-cozystack/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/external-systems/nixos-cozystack?label=release&color=d97757)](https://github.com/external-systems/nixos-cozystack/releases/latest)
[![docs](https://img.shields.io/website?url=https%3A%2F%2Fnixos-cozystack.external.systems%2F&label=docs&up_message=online&down_message=offline)](https://nixos-cozystack.external.systems/)
[![license](https://img.shields.io/github/license/external-systems/nixos-cozystack)](https://github.com/external-systems/nixos-cozystack/blob/main/LICENSE)
[![built with Nix](https://img.shields.io/badge/built_with-Nix-5277C3?logo=nixos&logoColor=white)](https://nixos.org)

[Cozystack](https://cozystack.io) is a platform on Kubernetes: tenants,
managed apps (databases, Kubernetes clusters), virtual machines and
private networks through one API. It is built for Talos Linux and has
"generic" variants for other distributions.

This repo makes NixOS a first-class host for it:

- a **NixOS module** for the host side of a cozystack node,
- **pinned release data**, so an install needs no internet,
- **hermetic VM tests** that install a cozystack release in NixOS VMs.

<iframe src="slides/index.html" title="Slide deck"
  style="width: 100%; aspect-ratio: 16 / 9; border: 0;"
  allowfullscreen></iframe>

## Status

| Piece | State |
|---|---|
| Does cozystack run on NixOS? | proven for two variants, see below |
| The module | planned, [roadmap](roadmap.md) |
| The VM test suites | planned; the method is proven, [testing](testing.md) |

Proven on 2026-12-19 and 2026-12-20 with cozystack v1.8.0, k3s 1.36 and
NixOS unstable, in probes kept in external-systems/clanServices
(`specs/evidence/`):

- `isp-hosted-slim` installs on a cluster that already has Cilium, with
  the internet and air-gapped in a hermetic VM test.
- `isp-full-generic` installs complete on NixOS: Kube-OVN, Cilium,
  LINSTOR on DRBD, KubeVirt. A tenant, a Postgres, a virtual machine
  with live migration and a private network all worked.

## Pages

- [SPEC](https://github.com/external-systems/nixos-cozystack/blob/main/SPEC.md): the decisions, numbered.
- [Design](design.md): the layers, the variants and the choice between them.
- [Host requirements](host-requirements.md): what NixOS must add.
- [Networking](networking.md): the variants' networks and what was measured.
- [Testing](testing.md): how an air-gapped VM test works.
- [Coverage](coverage.md): which cozystack features are tested.
- [Upstreaming](upstreaming.md): the path to nixpkgs and to cozystack.
- [Roadmap](roadmap.md).
