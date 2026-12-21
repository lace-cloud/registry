# Deployment Role (system linode)

`lace/deployment-role`, a Lace deployment's role on an Akamai Cloud account an
org admin connected to Lace: the scopes the deployment's tokens carry.

Lace runs this module as the deployment's role Stack. An org admin connects the
account with **Connect a cloud account › Akamai Cloud account**, pasting a
personal access token that the account's restricted Lace user made in Cloud
Manager; Lace stores it sealed for the organization. A deployment admin creates
the role from **New connection › Akamai Cloud**. A Runner plans the Stack and,
once the Run's approvals pass, applies it with a token Lace mints from the
stored one for that job alone. The deployment's connection then uses `identity`
and `scopes`. **Change permissions** on the connection page starts a new Run on
the same Stack, and **Destroy the role**, after disconnecting, starts a destroy
Run.

## What it creates

Nothing in Akamai Cloud. An Akamai Cloud token acts as the user who made it, and
reaches no further than its scopes, so the deployment's role is a set of scopes,
not an object in the account. The module reads the restricted Lace user's
profile (`linode_profile`) and returns its username as `identity`, beside
`scopes`. Reading the profile takes no OAuth scope
([Get a profile](https://techdocs.akamai.com/linode-api/reference/get-profile)),
so the role Stack reads it with whatever token its job carries.

For each job on the deployment's connection, Lace mints a personal access token
from the stored one, as the restricted Lace user, and every such token stays
within `scopes`. Akamai Cloud mints a token with at most the scopes of the token
that mints it
([Create a personal access token](https://techdocs.akamai.com/linode-api/reference/post-personal-access-token)),
so no deployment's token reaches past the stored token's scopes. Every call a
token makes also needs a role of the restricted Lace user's holding that call's
permission, as each page of Akamai's API reference names it.

The module declares no provider block: the provider reads the token Lace mints
for the job from `LINODE_TOKEN`
([terraform-provider-linode v4.10.0](https://github.com/linode/terraform-provider-linode/blob/v4.10.0/docs/index.md)).

## Inputs

You set these two when you create the role or change its permissions:

| Variable | Type | What it does |
|---|---|---|
| `name` | string | The role's name, which Lace shows it by. It names nothing in Akamai Cloud. |
| `scopes` | list(string) | The scopes the deployment's tokens stay within, each a product's `read_only` or `read_write`, as Akamai's [OAuth reference](https://techdocs.akamai.com/linode-api/reference/get-started#oauth-reference) lists them. |

Lace offers only scopes within the stored token's and checks the list before
the module runs; a refusal names the rule the list breaks.

## Outputs

| Output | Value |
|---|---|
| `identity` | The username of the account's restricted Lace user, as whom every token Lace mints for the deployment acts. |
| `scopes` | The deployment's scopes, which every token Lace mints for the deployment's jobs stays within. |
