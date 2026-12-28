# Contributing

This repository holds the `lace` organization's registry artifacts. Pull
requests are reviewed by `@lace-cloud/platform-team`.

## Folder shape

```
<axis>/<author>/<name>/manifest.yaml
<axis>/<author>/<name>/README.md
modules/<system>/…/manifest.yaml
```

`<axis>` is one of `scanners`, `handlers` or `agents`, and `<author>` is
`lace`. A module sits under its system's directory, `modules/<system>/`, as in
`modules/aws/lace/deployment-role/`, and carries its `*.tf` files beside
`manifest.yaml` and `README.md`; its manifest names it and its version, not its
path. Every other axis is a manifest and a README.

What each axis's manifest must declare is in the
[registry docs](https://lace.cloud/docs/registry). The publish endpoint is the
contract: it validates every manifest against its axis when it is published.

## What the check enforces

`check.yml` runs on every pull request into `develop` (against QA) or `main`
(against production) and fails it unless each changed manifest:

- for a module, passes `lace module validate` with the verdict
  `already-lace-style`;
- passes the registry's publish validator, `lace registry validate`, with its
  README;
- declares a version that Lace either does not hold and has not withdrawn, or
  holds with this same content (for a module, the same tree, Bundle and
  lockfile beside the manifest), which a publish of it answers `unchanged`.

## Lace's defaults

The directories under `agents/lace/`, `handlers/lace/`, `scanners/lace/` and
`modules/<system>/lace/` are Lace's defaults. `publish.yml` leaves them alone
(its `skip`): each Lace publishes them from its own deploy, from the copy Lace
vendors at a commit of this repository. A change to one lands in this order:

1. Push it to a branch here, with a new `version`.
2. Lace vendors that commit, and its `develop` and then its `main` take it:
   QA's and then production's deploys publish it.
3. Open the pull requests into `develop` and then `main`. Each passes its check
   once the Lace it is checked against holds the version with the same content.

Every other directory, a catalog module among them, publishes to production
when its change merges into `main`.

## Review checklist

- [ ] The check passes.
- [ ] Each artifact's identity is unique across the repository:
      `(axis, author, name)`; for a module, each release is:
      `(author, name, system, version)`, its system being the manifest's
      `bundle.system`, so a module's earlier versions may each sit in a
      directory of their own.
- [ ] `README.md` sits beside `manifest.yaml` and explains what the artifact does
      and how to configure it.
- [ ] No secrets, credentials or customer data in any manifest or README.

## Manifest immutability

Once a version is published, its content is frozen. Publishing different
content at the same release, `(axis, author, name, version)` or a module's
`(author, name, system, version)`, is refused with `409`. To ship a fix, bump
`version`.
