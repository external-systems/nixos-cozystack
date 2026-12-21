# AGENTS.md

external-systems/nixos-cozystack: cozystack (https://cozystack.io) on
NixOS. It will hold a plain NixOS module for the host side of a
cozystack node (`nixosModules.cozystack`), pinned release data (images
and the packages artifact by digest) and hermetic NixOS VM tests that
install a cozystack release with no internet. No clan here: the clan
service that uses the module lives in external-systems/clanServices.
The long-term goal is upstream: the module's core to nixpkgs, the VM
tests to the cozystack project. Public repo.

## Layout
- `SPEC.md`: the contract: scope, the module's shape, releases, tests, the tree, the order of work. Read it before any change; a change that breaks a decision changes it in the same PR.
- Planned tree (SPEC S16), each part where it will go upstream: `nixos/modules/cozystack/` (the module, nixpkgs only), `nixos/tests/` (one small test), `pkgs/` (cozystack's CLI tools, the pin tool), `releases/<version>/` (manifests and image pins per variant), `vm-tests/` (the hermetic suites).
- `flake.nix`: consumer-facing inputs (all follow external-systems/pkgs); imports `org-pkgs.flakeModules.default` (treefmt, docs and slides, lock-sync). No dev partition, no `dev/flake.nix`.
- `flake-parts/`: consumer-facing flake-parts modules, auto-imported (import-tree).
- `flake-parts/docs.nix`: `docs.*` settings that differ from the org defaults (pkgs' "Docs and slides" page).
- `devenv.yaml` + `devenv.lock` + `devenv.nix`: the dev shell. The org shell comes from external-systems/pkgs (`org-pkgs/devenv` in devenv.yaml).
- `vm-tests/` (from the first suite on): NixOS VM tests, one `nixosLib.runTest` module per file (flakeModules.vmTests from org-pkgs). Built as `legacyPackages.<system>.vmTests.<name>`, never in `checks`.
- `documentation/`: MkDocs site (`docs/*.md`) and reveal.js deck (`slides/slides.md`). The MkDocs config and the deck's index.html are generated.
- `.github/workflows/ci.yml`: the org standard CI, calling the org-ci reusable workflow in external-systems/pkgs. On pushes to `main` only: the Pages deploy and the `<major>.<minor>.<commits>` release tag. Nothing runs on a pull request. Change CI only in pkgs, never here. `.github/rulesets/default.json`: the org branch ruleset (required status `local / flake-check`).
- `.vscode/`: nixd (Nix language server) settings, resolved from this flake's own inputs and `debug` options; nixd and alejandra come from the devenv shell.

## Tool loop
- The shell is devenv. If `DEVENV_ROOT` is unset, run commands with `devenv shell -- <cmd>`.
- `git add` new files before any `nix` command.
- `fmt`, then `check`. Both must pass before a change is done.
- After `nix flake update org-pkgs`, run `sync-locks` in the same commit.
- VM tests: `vm-test --list`, `vm-test <name>` (local KVM) or `vm-test <name> --remote` (remote builder). Exit code is the result; logs in `.vm-tests/<name>/`.

## Rules
- A variant is never bent (SPEC S2): no dual-stack full variant, no `iaas` on a hosted variant.
- The module never creates, formats or wipes a disk or a storage pool, never creates tenants or apps, and never configures BGP or an edge (SPEC S5).
- A new or changed suite updates `documentation/docs/coverage.md` in the same PR.
- Load the `nix-style` skill before editing any `.nix` file.
- No dev-only inputs: tooling comes from org-pkgs. A test-only input that must not reach consumers is the rare case for a dev partition (ask first).
- Work on a branch and open a PR. Never push to `main`. Push with `push`, never bare `git push`: the check is local (the `pre-push` hook runs `check`; GitHub Actions checks nothing) and `push` posts the status `local / flake-check` a merge needs.
- VM tests run only by hand (`vm-test`), never in `checks`; they stay hermetic (no network, fake secrets built at build time).
- Upstream first: the module's core uses only nixpkgs (no flake-only input, no org-pkgs option), so it can move to nixpkgs unchanged. Org tooling stays in `flake-parts/`, `devenv.*` and the tests.
- Cozystack itself is never patched or forked here. A finding that needs a change there is an issue or PR upstream.
- A claim in `documentation/docs/` says how it is known: proven by a run (with date and cozystack version), read from the source, or expected.
- No telemetry from a test: every install sets `telemetry.disabled` and the operator's `--disable-telemetry`.
- Never commit build output (`result*`, `_site/`, `site/`): docs and slides are built and deployed by CI on `main`.
