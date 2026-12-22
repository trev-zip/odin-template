---
name: fix-vulnerable
description: Fixes failures reported by the vulnerable workflow, which runs osv-scanner, flake-checker and zizmor. Use when the vulnerable workflow fails, or when asked about an OSV or CVE advisory, an outdated nixpkgs input or a zizmor finding.
---

# Fix Vulnerable

The `vulnerable` workflow runs weekly in each forge directory (`.github`, `.gitea`, `.forgejo`, `.tangled`) that exists, with a job for each tool. Tangled runs each tool as its own workflow (`vulnerable-nix`, `vulnerable-odin`) and skips zizmor, which only audits Actions workflows. Read the failed job's log to find which tool failed and why, then reproduce it locally in the `vulnerable` dev shell:

```sh
nix develop .#vulnerable -c osv-scanner scan source -r --include-git-root --x-no-default-plugins --x-plugins directory .
nix develop .#vulnerable -c flake-checker -f
nix develop .#vulnerable -c zizmor .github/workflows
```

## osv-scanner

Odin has no package manager, so osv-scanner looks up the commit of each Git submodule, and fingerprints C libraries whose source is bundled in directories such as `deps` and `vendor`. It reports a submodule as `.git/deps/<name>` and bundled source by its own path. Few advisories cover Odin code, so findings are usually in C libraries.

Run it in a normal clone after `git submodule update --init --recursive`. In a Git worktree, osv-scanner can't see the submodules, so it fails with "No package sources found" or only checks bundled source.

A pass doesn't prove that the dependencies are safe. osv-scanner misses advisories that don't list affected commits, submodules of submodules, prebuilt libraries, and Odin code copied into the project.

1. Read the advisory at `https://osv.dev/<id>` for the commit or version that fixes it. The report doesn't show a fixed version for commits.
2. For a submodule, check for an open Renovate PR first. Renovate doesn't merge new commits of untagged submodules automatically, so the fix may be waiting for review. Otherwise check out a fixed commit, and update `branch` in `.gitmodules` if it names a version tag:

   ```sh
   git -C deps/<name> fetch --tags
   git -C deps/<name> checkout <commit or tag>
   git add .gitmodules deps/<name>
   ```

3. For a library bundled inside a submodule, update the submodule to a commit that bundles a fixed version. For one copied into the project, replace the copy.
4. Only when no fixed version exists, or the vulnerable code is unreachable, ignore the advisory in `osv-scanner.toml` at the root of the project, with a reason, and tell the user. Add `--config osv-scanner.toml` to the osv-scanner command in every forge's workflow, because osv-scanner otherwise only reads the file for sources in the same directory. Ignoring an ID also ignores its aliases, and `ignoreUntil` is an optional date after which it is reported again:

   ```toml
   [[IgnoredVulns]]
   id = "CVE-0000-00000"
   ignoreUntil = 2030-01-01
   reason = "reason"
   ```

## flake-checker

flake-checker fails when a nixpkgs input is outdated (over 30 days old), not owned by `NixOS`, or tracks an unsupported branch. Renovate only updates Nix inputs during its weekly lock file maintenance, which automerges.

1. Check for an open Renovate lock file maintenance PR. If one exists, its checks are probably failing, so fix the failure on that PR's branch instead of opening a competing one.
2. Otherwise run `nix flake update`, then fix anything the update breaks.
3. For an owner or branch failure, change the input's URL in `flake.nix` to a supported `NixOS/nixpkgs` branch.

## zizmor

zizmor audits the workflows for security issues. CI runs its online audits with a GitHub token. Locally, set `GH_TOKEN` to enable them, for example with `GH_TOKEN=$(gh auth token)`, or they're skipped.

1. Fix the finding in every forge directory that has the workflow, not only the one that failed. The forges' workflows differ: GitHub and Gitea set `permissions`, while Forgejo doesn't support them and uses `enable-openid-connect`. Adapt the fix to each forge rather than copying it.
2. Pinned action updates (`unpinned-uses`, known vulnerable versions) are Renovate's job, so check for an open Renovate PR first.
3. Only when a finding doesn't apply to a forge, ignore it with an inline `# zizmor: ignore[<audit>]` comment on the flagged line, as the Forgejo workflows do for `excessive-permissions`.

## Finish

Run `nix flake check`, and confirm each tool that failed now passes locally.
