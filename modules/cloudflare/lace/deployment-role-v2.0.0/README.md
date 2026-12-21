# Deployment Role (system cloudflare)

`lace/deployment-role`, a Lace deployment's role on a Cloudflare account an
org admin connected to Lace: the policies the deployment's tokens carry.

Lace runs this module as the deployment's role Stack. An org admin connects the
account with **Connect a cloud account › Cloudflare account**, pasting a token
that the account's Lace member made from the **Create additional tokens**
template; Lace stores it sealed for the organization. A deployment admin creates
the role from **New connection › Cloudflare**. A Runner plans the Stack and,
once the Run's approvals pass, applies it with a token Lace mints from the
stored one for that job alone. The deployment's connection then uses `identity`
and `policies`. **Change permissions** on the connection page starts a new Run
on the same Stack, and **Destroy the role**, after disconnecting, starts a
destroy Run.

## What it creates

Nothing in Cloudflare. A Cloudflare user token acts as the member who made it,
and a token cannot be created beyond the permissions that member holds on the
account ([Troubleshooting API tokens](https://developers.cloudflare.com/fundamentals/api/troubleshooting/)),
so the deployment's role is a set of policies, not an object in the account. The
module reads the Lace member's own user (`cloudflare_user`) and returns its
user id as `identity`, beside `policies`. Reading it takes User Details Read on
the member's user
([cloudflare_user](https://github.com/cloudflare/terraform-provider-cloudflare/blob/v5.29.0/docs/data-sources/user.md)),
which Lace adds to the role Stack's job token alone.

For each job on the deployment's connection, Lace mints a user token from the
stored one, as the Lace member, and every such token stays within `policies`.

The module declares no provider block: the provider reads the token Lace mints
for the job from `CLOUDFLARE_API_TOKEN`
([terraform-provider-cloudflare v5.29.0](https://github.com/cloudflare/terraform-provider-cloudflare/blob/v5.29.0/docs/index.md)).

## Inputs

You set these two when you create the role or change its permissions:

| Variable | Type | What it does |
|---|---|---|
| `name` | string | The role's name, which Lace shows it by. It names nothing in Cloudflare. |
| `policies` | list(object) | The policies the deployment's tokens stay within, as Lace resolves them from the account's ceiling: each permission group (`groups`: its `name`, the `id` Cloudflare mints a token with, and the `read` group it pairs with, or null) on one `resource`: the account (`kind = "account"`), a zone (`kind = "zone"`, `zoneId`) or an R2 bucket for the bucket-item groups (`kind = "bucket"`, `bucket`, `jurisdiction`), as Cloudflare's [token policies](https://developers.cloudflare.com/fundamentals/api/how-to/create-via-api/) name their resources. |

Lace offers only permission groups within the account's ceiling and checks the
list before the module runs; a refusal names the rule the list breaks.

## Outputs

| Output | Value |
|---|---|
| `identity` | The Cloudflare user id of the account's Lace member, as whom every token Lace mints for the deployment acts. |
| `policies` | The deployment's policies, which every token Lace mints for the deployment's jobs stays within. |
