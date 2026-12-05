# Team Role (system linode)

A Lace team's role on an Akamai Cloud account an org admin connected to Lace:
the scopes the team's tokens carry.

Lace runs this module as the team's role Stack. An org admin connects the
account with **Connect a cloud account › Akamai Cloud account**, pasting a
personal access token that the account's restricted Lace user made in Cloud
Manager; Lace stores it sealed for the organization. A team admin creates the
role from **New connection › Akamai Cloud**. A Runner plans the Stack and, once
any approval passes, applies it with a token Lace mints from the stored one for
that job alone. The team's connection then uses `identity` and `scopes`.
**Change permissions** on the connection page starts a new Run on the same
Stack, and **Destroy the role**, after disconnecting, starts a destroy Run.

## What it creates

Nothing in Akamai Cloud. An Akamai Cloud token acts as the user who made it,
and reaches no further than its scopes, so the team's role is a set of scopes,
not an object in the account. The module reads the restricted Lace user's
profile (`linode_profile`) and returns its username as `identity`, beside
`scopes`. Reading the profile takes no OAuth scope
([Get a profile](https://techdocs.akamai.com/linode-api/reference/get-profile)),
so the role Stack reads it with whatever token its job carries.

For each of the team's jobs, Lace mints a personal access token from the stored
one, as the restricted Lace user, and every such token stays within `scopes`.
What holds each token in:

- **Akamai Cloud.** A token is minted with at most the scopes of the token that
  mints it
  ([Create a personal access token](https://techdocs.akamai.com/linode-api/reference/post-personal-access-token)),
  so no team's token reaches past the stored token's scopes. Every call a token
  makes also needs a role of the restricted Lace user's holding that call's
  permission, as each page of Akamai's API reference names it.
- **No account scope.** A token holding `account:read_write` makes tokens of
  its own
  ([Create a personal access token](https://techdocs.akamai.com/linode-api/reference/post-personal-access-token)),
  so `scopes` holds no `account:` scope, and the module refuses one.

The module declares no provider block: the provider reads the token Lace mints
for the job from `LINODE_TOKEN`
([terraform-provider-linode v4.10.0](https://github.com/linode/terraform-provider-linode/blob/v4.10.0/docs/index.md)).

## Inputs

You set these two when you create the role or change its permissions:

| Variable | Type | What it does |
|---|---|---|
| `name` | string | The role's name, which Lace shows it by. It names nothing in Akamai Cloud. |
| `scopes` | list(string) | The scopes the team's tokens stay within, each a product's `read_only` or `read_write`, as Akamai's [OAuth reference](https://techdocs.akamai.com/linode-api/reference/get-started#oauth-reference) lists them. |

Lace offers only scopes within the stored token's, and refuses any other, any
`account:` scope, and `lke:read_write` without `events:read_only`: destroying
an LKE cluster waits until the account's events show each of its nodes deleted
([terraform-provider-linode v4.10.0, `deleteResource`](https://github.com/linode/terraform-provider-linode/blob/v4.10.0/linode/lke/resource.go)),
and listing events takes `events:read_only`
([List events](https://techdocs.akamai.com/linode-api/reference/get-events)).

## Outputs

| Output | Value |
|---|---|
| `identity` | The username of the account's restricted Lace user, as whom every token Lace mints for the team acts. |
| `scopes` | The team's scopes, which every token Lace mints for the team's jobs stays within. |
