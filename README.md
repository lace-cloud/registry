# registry

Lace's own registry repository. It holds the `lace` organization's artifacts:
the default modules, scanners, handlers and agents every Lace organization
installs, and Lace's catalog modules. It runs the same two GitHub Actions any
organization's registry repository uses, from
[`lace-cloud/actions`](https://github.com/lace-cloud/actions):
`lace-cloud/actions/registry-check` on pull requests and
`lace-cloud/actions/registry-publish` on merges to `main`.

Lace's defaults reach each Lace from that Lace's own deploy: Lace vendors them
from a commit of this repository, and every deploy publishes the copy its
commit holds. This repository's publish leaves them alone and publishes the
catalog modules.

To run a registry repository for your own organization, follow
[Publishing to the registry from CI](https://lace.cloud/docs/registry-publishing).

## Layout

```
registry/
├── modules/     ← Terraform modules
├── scanners/    ← Observatory scanners
├── handlers/    ← Handlers (Run gates)
└── agents/      ← Agents
```

A scanner, handler or agent is a directory `<axis>/<author>/<name>/` holding
`manifest.yaml` and `README.md`; Lace's defaults live under `<axis>/lace/`. A
module is a directory under its system's, `modules/<system>/`, holding
`manifest.yaml`, `README.md` and its `*.tf` files, as in
`modules/aws/lace/deployment-role/`. Its manifest names it and its version, not
its path, so an earlier version of a module can sit in a directory of its own
beside the current one, as `modules/gcp/lace/deployment-role-v2.0.0/` does.
Lace's default modules live under `modules/<system>/lace/`; the catalog modules
under `modules/<system>/<service>/<resource>/`.

## Workflows

| File | Runs on | What it does |
|---|---|---|
| `check.yml` | a pull request to `develop` or `main` | `registry-check` checks every manifest the pull request changes against a Lace (QA, https://qa.lace-qa.workers.dev, for `develop`; production, https://lace.cloud, for `main`): for a module, a `lace module validate` verdict of `already-lace-style`; the registry's publish validator (`lace registry validate`) on its manifest and README; and its version's standing in that Lace (`lace registry validate --standing`): a version it does not hold and has not withdrawn passes, as does one it holds with this same content, and one it holds with other content, or has withdrawn, fails. |
| `publish.yml` | a push to `main`, or a dispatch on `main` | `registry-publish` publishes to production, https://lace.cloud, as a trusted CI origin of the `lace` organization there, every manifest the push changed, or the one directory a dispatch names as `path`, except the directories Lace's deploys publish: its `skip` names `agents/lace/*`, `handlers/lace/*`, `scanners/lace/*` and `modules/*/lace/*`, so it leaves out each changed default and refuses a dispatch of one. |

`check.yml` and `publish.yml` are the two files the publishing guide gives every
organization, `publish.yml` with the hand republish the `registry-publish` action
documents and the `skip` its README describes for directories another publisher
publishes. Lace's API holds every commit Lace vendors to that `skip`: its
`test:registry-pin` fails unless the pinned commit's publish names exactly the
directories Lace vendors.

## Branches

```
feature/* → develop → main
```

A pull request into `develop` is checked against QA, and a `develop` → `main`
pull request against production. Merging into `develop` publishes nothing;
merging `develop` into `main` publishes the catalog modules it changed to
production.

A default changes in this order, and no step waits on a later one:

1. Push the change to a branch of this repository.
2. Lace vendors that commit (its pin may name a commit on any branch).
3. Lace's `develop` takes it, and QA's deploy publishes it.
4. Lace's `main` takes it, and production's deploy publishes it.
5. The pull requests carrying it into `develop` and then `main` pass their
   check: the Lace each is checked against already holds the version with the
   same content (`same`). A default whose manifest names code Lace runs
   in-tree validates once that Lace runs the code.

## Publishing identity

The publish job holds no Lace credential: it publishes with its own GitHub
Actions ID token, which production takes from the origin the `lace`
organization there registered (Settings → Trusted CI origins), with the public
publish grant:

| Origin | Registered in | Publishes to |
|---|---|---|
| `publish.yml` on `refs/heads/main` | the production `lace` organization | https://lace.cloud |

A job of an origin not yet registered is refused and presents itself to the
`lace` organization, whose admin registers it. Whoever can push to `main` can
publish the catalog modules to production.

## Manifest envelope

Every artifact's `manifest.yaml` starts with the same envelope:

```yaml
apiVersion: '1'
axis: module | scanner | handler | agent
author: lace                  # kebab-case, 1-64 characters
name: iam-role                # kebab-case, 1-64 characters
version: v1.0.0               # v-prefixed semver
displayName: AWS IAM Role     # 1-96 characters
description: ...              # optional
categories: [iam, security]   # optional
configSchema: { ... }         # JSON Schema for per-install config
```

Each axis adds its own fields on top. A scanner, handler or agent declares
where its code runs:

```yaml
runtime:
  location: in-tree | external
  # external also declares dispatch: lace-pull | customer-push | customer-poll
```

A module declares the Terraform system it is written for:

```yaml
bundle:
  system: aws                 # lowercase letters and digits, 1-64 characters
```

The system is part of a module's identity. A scanner, handler or agent is
`(axis, author, name)`, unique within its axis and author; a module is
`(author, name, system)`, published at `lace.cloud/<author>/<name>/<system>`,
and each such address has its own versions, as Terraform's
[module registry protocol](https://developer.hashicorp.com/terraform/internals/module-registry-protocol)
has it. So one module name carries a version line for each system it is
written for: `lace/deployment-role` has one for each of `aws`, `cloudflare`,
`gcp`, `kubernetes` and `linode`.

The publish endpoint validates each manifest against its axis when it is
published; the [registry docs](https://lace.cloud/docs/registry) list what each
axis needs.

## Publishing rules

- A release is its identity and its version: `(axis, author, name, version)`,
  and for a module `(author, name, system, version)`.
- Publishing is idempotent on the release and the manifest's content.
  Re-publishing identical content reports `unchanged`, and the check passes a
  version a Lace already holds with identical content.
- A manifest is immutable per release. Publishing different content at a
  release that already exists is refused with `409`. Bump `version` to ship a
  change.

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md).

```bash
git checkout develop && git pull
git checkout -b feature/scanner-foo
mkdir -p scanners/lace/foo
# write scanners/lace/foo/manifest.yaml and README.md
git add scanners/lace/foo
git commit -m "feat(scanners): lace/foo"
git push -u origin feature/scanner-foo
gh pr create --base develop
```

## Troubleshooting

### The publish job is refused and presents itself to the `lace` organization

No trusted CI origin of the production `lace` organization admits the job: a
first run, or a run of another workflow or branch. An admin of that
organization registers the origin in the table above (Settings → Trusted CI
origins) with the public publish grant; run the job again.

### The check fails with `which the registry already holds with other content`

The Lace the pull request is checked against holds this version with other
content, or under the other visibility. Bump `version` in the manifest and push
again. For a default, Lace vendors the new version (above) before the pull
request passes.

### The publish job fails with `Manifest already published at this identity with different content`

Bump `version` in the manifest and push again.
