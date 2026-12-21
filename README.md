# nixos-cozystack

[![ci](https://img.shields.io/github/actions/workflow/status/external-systems/nixos-cozystack/ci.yml?branch=main&label=ci&logo=github)](https://github.com/external-systems/nixos-cozystack/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/external-systems/nixos-cozystack?label=release&color=d97757)](https://github.com/external-systems/nixos-cozystack/releases/latest)
[![docs](https://img.shields.io/website?url=https%3A%2F%2Fnixos-cozystack.external.systems%2F&label=docs&up_message=online&down_message=offline)](https://nixos-cozystack.external.systems/)
[![license](https://img.shields.io/github/license/external-systems/nixos-cozystack)](https://github.com/external-systems/nixos-cozystack/blob/main/LICENSE)
[![built with Nix](https://img.shields.io/badge/built_with-Nix-5277C3?logo=nixos&logoColor=white)](https://nixos.org)

[Cozystack](https://cozystack.io) on NixOS: a NixOS module for the host
side, pinned release data, and hermetic NixOS VM tests that install a
cozystack release with no internet.

Status: the contract is [SPEC.md](SPEC.md); the design and the evidence
are written down; the module and the test suites are the next pull
requests. See the [docs](https://nixos-cozystack.external.systems/) and
the roadmap there.

## What it will provide

- `nixosModules.cozystack`: what a NixOS node needs so that a cozystack
  variant runs on it (kernel modules, DRBD, paths, one containerd
  setting), and the install of the operator and the platform Package.
- Pinned release data: per cozystack release, the images and the
  packages artifact by digest, as Nix fixed-output fetches.
- VM tests: one suite per supported variant, air-gapped, run by hand.

It is not tied to clan. A clan service that uses the module lives in
external-systems/clanServices.

## Develop

Needs Nix and devenv.

```sh
devenv allow     # auto-activates the shell on cd (after `devenv hook`)
fmt              # format and lint
check            # nix flake check
docs-build       # static docs to ./result-docs; open index.html from disk
devenv up        # live docs on :8981 and slides on :8982
```

## CI and branch protection

`.github/workflows/ci.yml` is the org standard: it calls the `org-ci`
workflow in external-systems/pkgs. The branch ruleset is
`.github/rulesets/default.json`; the required status is
`local / flake-check`, posted by `push` after a passed local `check`. Change CI only in pkgs.

## License

MIT.
