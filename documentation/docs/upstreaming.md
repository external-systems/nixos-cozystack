# Upstreaming

Three targets, with different rules (SPEC S18).

| Part | Target | When |
|---|---|---|
| the module, a small test, the tools | nixpkgs | once the module exists and three releases passed |
| a NixOS docs page, the VM test job, findings | cozystack | after `isp-full-generic` passes offline here |
| the clan service | clan-community first | once it is used on a real fleet |

## nixpkgs: the module

What can go: `services.cozystack`, with the host requirements per
variant, the host checks, both install modes and offline mode, and
packages for cozystack's command-line tools.

What cannot: the pinned image sets and the full VM suites. They fetch
many gigabytes, which nixpkgs' tests do not do. A small test (the
module evaluates, the host side is in place) can.

So the rules here, from the first line of module code:

- The module's core uses only nixpkgs: no flake-only input, no option
  of the org's tooling.
- Options follow nixpkgs conventions (`enable`, `package`, typed
  settings, descriptions).
- Release data is an input to the module, not part of it.
- Checks are assertions and warnings, as in other nixpkgs modules.

nixpkgs reviewers judge code, not plans: no contact before the module
exists.

## Cozystack: NixOS as a tested host

What can go:

- A docs page "NixOS" beside its generic-Kubernetes page, from
  [host requirements](host-requirements.md).
- The VM suites, as a job that installs each release in NixOS VMs.
  Cozystack's own roadmap names a public conformance suite; hermetic VM
  runs fit that.
- The tool that derives a release's image list.
- Findings as issues: host paths a chart assumes (`/usr/src`,
  `/lib/modules`), the DRBD loader's rule, the containerd setting that
  KubeVirt needs on a generic cluster and that the generic docs do not
  name.

This repo is not a fork. Cozystack is never patched here; a needed
change is proposed there.

### The discussion with cozystack, planned

The owner's decision: no contact yet. First the work, then the talk.

**When:** after milestone 2 of the [roadmap](roadmap.md). Then there is
something to show: both tier 1 variants installed air-gapped in VM
tests, on a public repo with green results.

**Where:** a GitHub discussion or issue on cozystack/cozystack. Its
community chat is the place for a first short question.

**What to bring:**

- One line on what exists: a NixOS module and hermetic tests for two
  variants, with a link to the [coverage table](coverage.md).
- The findings, each as its own small issue with the fix. Small issues
  that are right build trust before a large request.
- Three offers, smallest first:
    1. a docs page "NixOS",
    2. the image-list tool,
    3. a test job per release.

**What to ask:**

- Would they take a NixOS page in the docs?
- Is a test job wanted in their CI, or better kept here and linked?
  Their runners need KVM and about 28 GB of memory for the full
  variant.
- Is a dual-stack `isp-full-generic` on their roadmap? This repo will
  not bend the variant (SPEC S2), so the answer decides whether a
  proposal is worth writing.
- Would they accept `iaas` on a hosted variant behind a switch, for
  clusters whose own CNI can carry KubeVirt? Today the chart refuses
  it.

**What not to do:** ask before there is a result, or send one large
pull request.

## Clan

The clan service stays in external-systems/clanServices while it
changes. It goes to clan-community once a real fleet runs on it;
clan-core takes few new services.

The Kubernetes clan service stays generic. It gains one switch, "who
owns the CNI" (the service, or nobody), and the cozystack service is a
separate, additive one that sets `services.cozystack` and reads the
cluster's facts from exports.

## Order

1. The module and the suites here, against one release.
2. The findings to cozystack as issues, then the discussion above.
3. A second and third release tested here, to show the pinning holds.
4. The module to nixpkgs.
5. The test job offered to cozystack.
