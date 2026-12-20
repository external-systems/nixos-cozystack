# Cozystack on NixOS

A NixOS module, pinned releases, hermetic VM tests.

Note: Press `S` for the speaker view, `F` for fullscreen.

---

## Why

- Cozystack: tenants, managed apps, virtual machines, one API
- Built for Talos, with "generic" variants
- NixOS is not a tested host today

---

## What is proven

Cozystack v1.8.0, k3s, NixOS, December 2026

- `isp-hosted-slim` on a cluster with its own Cilium
- the same install with no internet, in a VM test
- `isp-full-generic`: Kube-OVN, LINSTOR, KubeVirt

--

## The full variant, on NixOS

- 98 of 98 releases ready
- Postgres on replicated DRBD volumes
- a virtual machine, live migrated
- a private network
- LoadBalancer addresses over BGP, two paths

---

## What NixOS had to add

- Open vSwitch and Geneve modules
- DRBD 9 from Nix, one module option
- two host paths
- one containerd setting

Nothing changed in cozystack.

---

## Air-gapped tests

```text
pin by digest -> fixed-output fetch -> registry in the VM
             -> containerd mirror  -> operator points at it
```

22 objects, 14 minutes, no network.

---

## The layers

- NixOS module: the host side of a node
- release data: images and charts by digest
- VM tests: one suite per variant
- a clan service elsewhere, thin

---

## Where it goes

- the module to nixpkgs
- the tests and a docs page to cozystack

---

# Thanks
