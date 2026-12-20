# Upstreaming

Two targets, with different rules.

## nixpkgs: the module

What can go: `services.cozystack`, with the host requirements per
variant and the install of the operator and the platform Package, and
packages for cozystack's command-line tools.

What cannot: the pinned image sets and the full VM tests. They fetch
many gigabytes, which nixpkgs' tests do not do. A small test (the
module evaluates, the host side is in place) can.

So the rules here, from the first line of module code:

- The module's core uses only nixpkgs: no flake-only input, no option
  of the org's tooling.
- Options follow nixpkgs conventions (`enable`, `package`, typed
  settings, descriptions).
- Release data is an input to the module, not part of it.

## Cozystack: NixOS as a tested host

What can go:

- A docs page "NixOS" beside its generic-Kubernetes page, from
  [host requirements](host-requirements.md).
- The VM tests, as a job that installs each release in NixOS VMs.
  Cozystack's own roadmap names a public conformance suite; hermetic VM
  runs fit that.
- Findings as issues: host paths a chart assumes (`/usr/src`,
  `/lib/modules`), the DRBD loader's rule, the containerd setting that
  KubeVirt needs on a generic cluster and that the generic docs do not
  name.

This repo is not a fork. Cozystack is never patched here; a needed
change is proposed there.

## Order

1. The module and one suite per variant here, against one release.
2. The findings to cozystack as issues and a docs PR.
3. A second and third release tested here, to show the pinning holds.
4. The module to nixpkgs.
5. The test job offered to cozystack.
