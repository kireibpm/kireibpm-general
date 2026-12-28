# KireiBPM Branching and Release Policy

## Purpose

This document defines the default branching, pull request, versioning, tagging, and release model for KireiBPM repositories.

## Workspace Default: Existing `main` Only

For day-to-day KireiBPM work, use the repository's existing `main` branch. Do not create a
feature, fix, release, or WIP branch by default. Create or switch to another branch only when
the user makes a concrete request for that branch or workflow. This default takes precedence
over the branch-oriented examples and recommendations below unless the user explicitly asks
otherwise.

Working on local `main` does not authorize an external operation. A push or branch deletion
requires separate explicit user approval for the exact remote, branch, and commit/ref scope.
Only push a committed batch after its required gate succeeds. Never force-push.

Do not create a release tag by default. Create a tag only in response to a concrete user
request specifying the release/tag action; obtain explicit approval for the exact tag name,
target commit, and external operation before creating it. A release/tag request does not
authorize publishing or a GitHub release unless those actions are separately approved.

## Core Principles

1. Use the same workflow across all KireiBPM repositories.
2. Keep `main` always releasable.
3. Release from `main` only.
4. Use GitHub Issues as the default work tracker.
5. Keep one shared platform line for `MAJOR.MINOR`.
6. Allow `PATCH` to increase independently per repository or per published package.

## Primary Branch

KireiBPM uses `main` as the primary branch.

Rules:

- `main` contains the current development state.
- `main` should remain stable enough to release at any time.
- Direct pushes to `main` should be avoided in normal work.
- Changes should normally arrive through pull requests.

## Working Branches

Use the existing local `main` for normal work. The branch types below apply only when the user
explicitly requests a non-`main` branch for a specific task.

### Feature branches

Use:

- `feature/<issue-number>-<short-description>`

Examples:

- `feature/123-migrate-contract-model`
- `feature/241-add-npm-publish-workflow`

### Fix branches

Use:

- `fix/<issue-number>-<short-description>`

Examples:

- `fix/317-scoped-package-tagging`
- `fix/322-crowdin-pr-token`

Use `fix/*` for both normal bug fixes and urgent production fixes. KireiBPM does not use a separate `hotfix/*` branch type.

### WIP backup branches

- Create a clearly named `wip/<short-description>` branch only when the user explicitly requests
  a branch backup. A WIP backup may contain valuable unfinished work, even when its gate is red
  or not run, but it is **not** a completed batch or release candidate.
- Inspect the full intended contents for secrets and non-public data before committing. Exclude secrets,
  `.DS_Store`, generated/cache files and IDE noise in Studio and process-model. If the intended scope
  cannot be safely verified or preserved, stop and report the blocker.
- Preserve existing changes and the original index; when needed use a separate worktree. Record the
  branch, commit, scope, exclusions, gate and risks in the chronicle.
- Never merge WIP into `main` without a green gate and required checks; keep `main` protected.
- Completed green-gate batches are proposed for push independently, without waiting for other repositories.
  Each push, including WIP, requires showing the exact remote, branch and full commit range and a
  separate explicit user confirmation in the same conversation. Only KireiHistorian pushes; never force.

## GitHub Issues

KireiBPM should use GitHub Issues as the default work tracker.

Rules:

- Create an Issue for every planned feature, bug, or technical task.
- Put the Issue number in the branch name.
- Reference the Issue in the pull request.

## Pull Request Policy

Recommended rules:

- Open a pull request for every feature or fix branch.
- Merge into `main` only after required checks pass.
- Use `Squash and merge` as the default merge strategy.
- Keep pull requests focused on one topic.
- Delete a source branch only after separate explicit user confirmation.

### Merge Strategy Choice

Available GitHub merge strategies:

- `Create a merge commit`: keeps the full branch history, but makes `main` noisier.
- `Squash and merge`: collapses the branch into one clean commit on `main`.
- `Rebase and merge`: keeps a linear history, but preserves all branch commits individually.

Default recommendation for KireiBPM:

- use `Squash and merge`

Reason:

- branches are short-lived,
- source branches can be deleted after merge with separate explicit confirmation,
- one PR usually represents one logical change,
- `main` stays clean and readable.

## Versioning Policy

KireiBPM should use one shared platform line for `MAJOR.MINOR` across repositories.

That means:

- all repositories in `1.0.x` belong to the same compatibility line,
- moving from `1.0` to `1.1` is a platform-level decision,
- `PATCH` may increase independently in each repository.

Examples:

- `kireibpm-engine` `1.0.3`
- `kireibpm-ui-designer` `1.0.7`
- `kireibpm-web-components` `1.0.12`

Interpretation:

- `MAJOR.MINOR` identifies the common KireiBPM platform line,
- `PATCH` identifies the local release level of a repository or package.

### Semantic Versioning Meaning

- `MAJOR`: breaking platform compatibility change
- `MINOR`: new platform line with coordinated compatibility expectations
- `PATCH`: repository-level or package-level fixes and incremental updates

## Tagging Policy

Tags represent released versions.

### Standard repositories

For repositories that produce one main release artifact, use:

- `vX.Y.Z`

Examples:

- `v1.0.0`
- `v1.0.4`

### Monorepos with independently published packages

For monorepos such as `kireibpm-web-components`, use per-package tags:

- `<package-name>@X.Y.Z`

Examples:

- `search-box@1.0.8`
- `pagination-selector@1.0.5`
- `query-selector@1.0.6`

## Release Policy

Releases should be created only from `main`.

Recommended flow:

1. Work happens on `feature/*` or `fix/*`.
2. Changes are reviewed and merged into `main`.
3. `main` becomes the source of truth for release.
4. A release workflow or manual release process creates the version bump and tag.
5. Published artifacts are produced from the tagged state.

## Manual vs Automatic Releases

Default recommendation:

- keep releases manual,
- keep publishing manual,
- automate validation and packaging,
- avoid fully automatic publishing on every push.

This is especially appropriate for repositories that publish external artifacts or are still stabilizing migration and branding work.

## Release Branches

Do not use long-lived `develop` branches by default.

Do not use `release/*` branches unless there is a real stabilization need. In the normal case, release directly from `main`.

## Recommended Standard for KireiBPM

Unless a repository has a strong reason to differ, use the following standard:

- primary branch: `main`
- default work branch: existing `main`
- optional working branches, only on explicit user request: `feature/<issue-number>-<short-description>`, `fix/<issue-number>-<short-description>`
- work tracking: GitHub Issues
- release source: `main`
- merge strategy: `Squash and merge`
- standard repo tags: `vX.Y.Z`
- monorepo package tags: `<package-name>@X.Y.Z`
- shared platform line: common `MAJOR.MINOR`
- local release level: independent `PATCH`

## GitHub Repository Settings

Recommended GitHub settings:

- keep the default branch as `main`
- protect `main`
- require pull request before merge
- require required CI checks to pass
- never force-push
- do not automatically delete head branches; require separate explicit user confirmation
- enable `Squash and merge`
- disable other merge types unless there is a specific reason to allow them

## Practical Examples

The branch-creation steps in these examples apply only when the user explicitly requests that
branch-based workflow; otherwise, continue on the existing `main`.

### Example A: normal repository change

1. Create Issue `#120`.
2. Create `feature/120-rebrand-studio-menu`.
3. Open a pull request to `main`.
4. Merge with `Squash and merge`.
5. The source branch is deleted automatically.
6. Create release tag `v1.0.4` from `main`.

### Example B: fix branch

1. Create Issue `#121`.
2. Create `fix/121-login-null-pointer`.
3. Fix and validate.
4. Merge to `main` with `Squash and merge`.
5. Create release tag `v1.0.5` from `main`.

### Example C: monorepo package release

1. Merge package changes into `main`.
2. Run the package release workflow manually.
3. Tag the package as `search-box@1.0.9`.
4. Publish that package to npm.

## Anti-Patterns to Avoid

- introducing `develop` without a real integration need
- introducing `hotfix/*` when `fix/*` already covers urgent fixes
- forcing one shared `PATCH` number across all repositories
- releasing from feature or fix branches
- keeping long-lived topic branches open for too long

## Summary

The default KireiBPM model is:

- `main` as the primary branch
- short-lived `feature/*` and `fix/*` branches with Issue numbers
- GitHub Issues as the default tracker
- `Squash and merge` for pull requests
- source branch deletion only with separate explicit user confirmation
- releases and tags created from `main`
- one shared `MAJOR.MINOR` platform line
- independent `PATCH` versioning per repository or package