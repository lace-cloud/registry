# Sentry Issues

Reads the issues Sentry lists as unresolved for the projects and environments
named for each Stack, and raises an `application-issue` finding on that Stack
for each one. It reads no cloud: every finding it writes lives in Sentry, its
provider `external:sentry`.

## What to make in Sentry

- **An internal integration, and its token.** In Sentry, "navigate to
  Organization Settings > Integrations > Custom Integrations. From here, you
  can choose to create an internal or public integration"
  ([Integration Platform](https://docs.sentry.io/organization/integrations/integration-platform/)).
  Set its **Issue & Event** permission to **Read**, which grants the scope
  `event:read`, the scope of an issue read (the Issues & Events table maps
  `GET` to `event:read`,
  [Permissions & Scopes](https://docs.sentry.io/api/permissions/); the form's
  permission is labelled "Issue & Event", and its Read choice grants
  `event:read`, in Sentry's
  [permission choices](https://github.com/getsentry/sentry/blob/d6c840ea887d1da63c873286aa21ba0eeca0a89a/static/app/constants/index.tsx#L468-L476)).
  "Internal integrations automatically generate an authentication token when
  configured", and "these tokens do not expire automatically, but you can
  manually revoke them as needed"
  ([Internal Integrations](https://docs.sentry.io/organization/integrations/integration-platform/internal-integration/)).
- **Where the organization's data lives.** "You can check which region your
  organization is in by viewing your organization's settings page": `US` or
  `EU`. Lace reads a `US` organization at `us.sentry.io` and an `EU` one at
  `de.sentry.io`, the region-specific domains Sentry gives "to ensure that
  your API requests are only processed within your selected data storage
  location"
  ([Data Storage Location](https://docs.sentry.io/organization/data-storage-location/)).
  For a Sentry you host yourself, give its https address instead.

## Configuration

| Key | Required | What it holds |
|---|---|---|
| `organization` | yes | The slug of the Sentry organization to read. |
| `dataStorageLocation` | one of these two | `US` or `EU`, as the organization's settings page shows it. |
| `selfHostedUrl` | one of these two | The https address of a self-hosted Sentry. |
| `token` | yes | The internal integration's token. Lace stores it sealed, and no read returns it. |
| `query` | no | Sentry search terms added after `is:unresolved`. |
| `stacks` | yes, at least one | For each Stack: `stackId`, its `projects` (at least one, each a slug or an id) and, to narrow them, its `environments` (at least one when given). Each Stack is named once. |

The install is refused unless it gives exactly one of `dataStorageLocation`
and `selfHostedUrl`.

## What a scan does

Each scan of a Binding on a Stack:

- reads that Stack's entry in `stacks`; a Stack with none fails the scan, and
  the failure names the Stack;
- lists the organization's unresolved issues in the Stack's projects and
  environments, every page of them (Sentry's issue list applies `is:unresolved`
  by default: "A default query of is:unresolved is applied",
  [List an Organization's Issues](https://docs.sentry.io/api/events/list-an-organizations-issues/));
- reports each listed issue as an open finding, detected at the issue's last
  event and first detected at its first;
- resolves each finding the Binding holds open or acknowledged whose issue the
  list no longer holds.

A failed request fails the scan, and the scan writes nothing.

## The finding

An `application-issue` finding is titled with the issue's title, cut at 256
characters (the bound Lace holds a finding's title to), and links to the
issue's page in Sentry. Its severity is the issue's priority, word for word:
`high`, `medium` or `low`. An issue with no priority takes the one Sentry
starts an issue of its level at: "ERROR and FATAL start at High. WARNING
starts at Medium. DEBUG and INFO start at Low"
([Issue Priority](https://docs.sentry.io/product/issues/issue-priority/)).

Its payload:

| Field | What it holds |
|---|---|
| `shortId` | The issue's short id. |
| `project` | The slug of the project the issue is in. |
| `level` | The issue's level. |
| `priority` | The issue's priority, or null. |
| `issueCategory` | The issue's category. |
| `issueType` | The issue's type. |
| `substatus` | The issue's substatus, or null. |

## How a finding moves

- It resolves at the first scan whose list no longer holds its issue, once a
  read of the issue finds it gone from what the install watches: resolved,
  archived, deleted or merged into another, or with no event in the period
  Sentry's list searches. When that read gets no answer, the finding stays as
  it is until the next scan.
- An issue that comes back, listed again with a later event, reopens its
  finding: a regression ("A resolved issue that's come up again"), or an
  archived issue escalating
  ([Issue Status](https://docs.sentry.io/product/issues/states-triage/)).
  The scan records the findings it reopened together, and where the
  incident opener is bound, a batch that reaches its severity floor opens a
  new incident or is linked to the one open.
- An acknowledged finding stays acknowledged until the issue has a new event.
- A suppressed finding stays suppressed until a person moves it.
- The first scan brings every issue unresolved then, each first detected at
  Sentry's first event of it.
