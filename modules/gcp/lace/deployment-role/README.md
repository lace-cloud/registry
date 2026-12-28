# Deployment Role (system gcp)

`lace/deployment-role`, a Lace deployment's role on a Google Cloud project an
org admin connected to Lace: the project roles the deployment's Runs apply with
and its plans read with.

Only Lace runs this module, as the deployment's role Stack, and only as the
project's anchor: the access an org admin gave Lace with **Connect a cloud
account › Google Cloud project**, by applying the Terraform Lace generates for
it. A deployment admin creates the role from **New connection › Google Cloud**.
A Runner plans the Stack and, once any approval passes, applies it as the
anchor. The anchor's Project IAM Admin grants on the project let it grant the
ceiling's roles and Lace's read roles alone, which Google holds, but to any
member. Each of those grants names a list of at most ten roles, Google's limit
for one list
([limits on granting roles](https://docs.cloud.google.com/iam/docs/setting-limits-on-granting-roles)).
So a job holding the anchor could give any deployment's roles to anyone, and the
Stack's jobs run only on Lace's managed Runners or on a Runner an org admin
registered for the whole organization, never on a Runner registered for a team,
an environment or a deployment. The deployment's connection then uses `identity`
and `read_account`. **Change permissions** on the connection page starts a new
Run on the same Stack, and **Destroy the role**, after disconnecting, starts a
destroy Run.

## What it creates

Project role grants (`google_project_iam_member`), each adding one member to
one role and leaving every other member of that role as it is:

- **Where the role names no accounts** (`accounts` unset), to the role's two
  principal sets in the organization's workload identity pool, which only this
  role's Lace tokens federate as:
  - each of `roles` and `observer_roles`, to `executor_member`, which the
    deployment's Runs apply as;
  - each of `planner_roles`, to `planner_member`, which a plan or a scan reads as. They
    read and never write.
- **Where the role names accounts**, to the two service accounts an org admin
  made in the project for this role alone, for the products Google serves only
  to a service account:
  - each of `roles` and `observer_roles`, to `accounts.write`;
  - each of `planner_roles`, to `accounts.read`.

Each role's members are its own, so destroying one role removes its grants
alone and leaves another role's, even on the same project roles.

Every project role the anchor grants is one of the ceiling's roles or Lace's
read roles, and Google holds that.

## Provider configuration

The module's one provider block, in `providers.tf`, turns off the Google
provider's request batching and sets nothing else: the credential, and the
project every request bills, come from the Runner's environment for the
anchor; each grant names its project itself (`project_id`). The module is the
role Stack's root, so both leaf modules inherit
the block
([providers within modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers)).

Batching is off so that each grant is a request of its own, which changes one
role. Google admits a request through one of the anchor's lists only when
every role the request changes is on that list, so a request that changes
roles on two lists is refused, though each change alone would pass
([limits on granting roles](https://docs.cloud.google.com/iam/docs/setting-limits-on-granting-roles)).
With batching on, its default, the provider gathers the grants it makes to one
project at the same time into one such request; when Google refuses it, the
provider sends each grant again on its own, and those pass. Every apply whose
grants span two lists would so send the project a request Google refuses
before it succeeds. With batching off, no such request is sent. In
`hashicorp/google` 7.46.2, the version `.terraform.lock.hcl` pins
([source at v7.46.2](https://github.com/hashicorp/terraform-provider-google/tree/v7.46.2)):

- `google/transport/config.go:437-441` starts the batching settings at
  `EnableBatching: true`, and `:460-462` reads `enable_batching` from the
  block;
- `google/transport/batcher.go:180-183` sends each request on its own when
  batching is off; with it on, `:276-299` sends the combined request and,
  when it fails and combines more than one request, sends each again alone;
- `google/services/resourcemanager/iam_project.go:77-84` builds
  `google_project_iam_member` with `IamWithBatching`;
- `google/tpgiamresource/resource_iam_member.go:338-340` and `:457-459` hand
  every grant and every removal to the batcher
  (`google/tpgiamresource/iam_batching.go:31-43`); with batching off it sends
  each alone (`batcher.go:180-183`) as one read, change and write of the
  project's policy (`iam_batching.go:60-74`).

## Inputs

You set these when you create the role or change its permissions:

| Variable | Type | What it does |
|---|---|---|
| `name` | string | The role's name, which Lace shows it by. It names nothing in Google Cloud. |
| `roles` | list(string) | The project roles the deployment's Runs apply with. |
| `accounts` | object({ read = string, write = string }) | Optional: two service accounts an org admin made in the project for this role alone. Unset, the deployment's principal sets hold the roles. |

Lace offers only the roles in the project's ceiling, and refuses any other.

The variables whose description starts "Derived by Lace" are set by Lace from
the organization, the deployment and the connected project. Lace refuses a Stack
that sets one:

| Variable | What Lace sets |
|---|---|
| `org_id`, `deployment_id` | The organization and the deployment the role belongs to. |
| `project_id` | The Google Cloud project the org admin connected. |
| `executor_member`, `planner_member` | The principal sets of the role's executor and planner identities in the organization's workload identity pool. |
| `planner_roles` | The read roles a plan's refresh needs, with a content read (object contents, secret values, decryption) only where one of `roles` carries it. |
| `observer_roles` | The project roles Lace's own reads of the project need. |

## Outputs

| Output | Value |
|---|---|
| `identity` | Who the deployment's Runs apply as: `accounts.write` where the role names accounts, else `executor_member`. |
| `read_account` | `accounts.read` where the role names accounts, else null. |

Neither output is sensitive, so Lace reads both from the role Stack's state.
