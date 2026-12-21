# Deployment Role (system kubernetes)

`lace/deployment-role`, a Lace deployment's Kubernetes ServiceAccounts, in a
cluster an org admin connected to Lace.

Only Lace runs this module, as the deployment's role Stack, and only as the
cluster's anchor: the access an org admin gave Lace with **Connect a cloud
account › Kubernetes cluster**, by applying the Terraform Lace generates for it.
A deployment admin creates the role from **New connection › Kubernetes**. A
Runner plans the Stack and, once the Run's approvals pass, applies it as the
anchor. The deployment's connection then uses `apply_account`, its plan identity
and `plan_account`, and records `runtime_identities`, whose accounts the
deployment's CI jobs act as. **Change permissions** on the connection page
starts a new Run on the same Stack, and **Destroy the role**, after
disconnecting, starts a destroy Run.

## What it creates

Every ServiceAccount lives in namespace `lace`, which the anchor made for Lace
when the cluster was connected. Lace mints each token for a ServiceAccount with
a TokenRequest bound to a Secret, and Kubernetes finds that Secret in the
ServiceAccount's own namespace
([kubernetes v1.36.4, `TokenREST.Create`](https://github.com/kubernetes/kubernetes/blob/v1.36.4/pkg/registry/core/serviceaccount/storage/token.go#L86)),
so the ServiceAccount and its Secrets sit together there.

- **The apply account**, `lace/team-<deployment_id>-apply`, which the
  deployment's Runs apply as, holding each of `apply_bindings`.
- **The apply account's plan identity**,
  `lace/team-<deployment_id>-apply-plan`, which a Runner's plan of the
  deployment's Stacks runs as, holding each of
  `apply_plan_bindings`: the plan twin of each ceiling the apply account
  holds, where it holds it. A plan twin is the ClusterRole
  `lace:ceiling:<ceiling>:dry-run` the anchor made beside the ceiling: the
  ceiling's verbs narrowed to the reads, the writes a dry run sends
  (`create`, `update` and `patch`) and `escalate` and `bind`. The cluster's
  admission rule refuses this account every write that is not a dry run. Lace
  reads no output for it: its name is the apply account's, then `-plan`.
- **The plan account**, `lace/team-<deployment_id>-plan`, which a plan on a
  person's machine reads as, holding each of `plan_bindings`.
- **Each runtime identity's account**, `lace/team-<deployment_id>-run-<name>`
  for each of `runtime_identities`, which a CI job of one of the trusted CI
  origins the identity trusts acts as, holding each of the identity's
  `bindings`. Its name holds `run-`, so no runtime identity's account is ever
  named as the apply account, its plan identity or the plan account.

Each binding gives its ServiceAccount one of the cluster's ceilings, the
ClusterRole `lace:ceiling:<ceiling>` an org admin set when connecting the
cluster: in one namespace, as a RoleBinding there, or, with `namespace` null,
across the cluster, as a ClusterRoleBinding. A RoleBinding that names a
ClusterRole grants its permissions inside the RoleBinding's namespace alone
([Using RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding)).
Every binding is named `<ServiceAccount>:<ceiling>`, and a binding listed
twice is made once, so a ServiceAccount holds each ceiling once in each
namespace and once across the cluster.

A RoleBinding is made only in a namespace the cluster holds: the module lists
the cluster's namespaces
([`kubernetes_all_namespaces`](https://github.com/hashicorp/terraform-provider-kubernetes/blob/v3.6.0/docs/data-sources/all_namespaces.md)),
since Kubernetes rejects a request in a namespace that does not exist
([NamespaceLifecycle](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/#namespacelifecycle)).
A namespace made after an apply holds its RoleBindings from the next apply.

The apply account and its plan identity hold the deployment's claims, each a
ClusterRoleBinding naming both, since a Runner's plan dry-runs as the plan
identity and meets the cluster's rules as the apply does. The plan account
and a runtime identity's account hold none:

- **On each of the deployment's namespaces that a ceiling names**, every
  namespace in which `apply_bindings` hold a ceiling and that is one of
  `ceiling_namespaces`: `<apply account>:namespace:<namespace>`, binding the
  ClusterRole `lace:namespace:<namespace>`. The claim is what lets the
  deployment make the namespace, so it is made whether or not the namespace
  exists. Two deployments may claim one namespace, each with its own binding. A
  ceiling held across the cluster may be bound in a namespace no ceiling names:
  it gets its RoleBinding there and no claim, since the cluster's connection
  makes no role for that namespace.
- **On each of `machine_accounts`**: `<apply account>:machine-account:<account>`,
  binding the ClusterRole `lace:machine-account:<account>`.

The cluster's connection makes the ClusterRole of every namespace a ceiling
names and of every machine account it lists. The anchor holds `bind` on the
ceilings and those roles alone, and Kubernetes makes a binding only for a
caller that holds `bind` on the role it names or every permission the role
grants
([Restrictions on role binding creation or update](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#restrictions-on-role-binding-creation-or-update)).
So no ServiceAccount this module makes holds more than the ceilings and the
claims the cluster's connection allows.

None of the ServiceAccounts is ever adopted. An apply that meets one already in
`lace` fails.

The module declares no provider block: the provider reads the cluster's
address, the token Lace mints for the job and the cluster's certificate
authority from `KUBE_HOST`, `KUBE_TOKEN` and `KUBE_CLUSTER_CA_CERT_DATA`
([terraform-provider-kubernetes v3.6.0](https://github.com/hashicorp/terraform-provider-kubernetes/blob/v3.6.0/docs/index.md)).

## Inputs

You set these when you create the role or change its permissions:

| Variable | Type | What it does |
|---|---|---|
| `apply_bindings` | list(object({ ceiling = string, namespace = string })) | The ceilings the apply account holds, each in a namespace, or across the cluster with `namespace` null. |
| `plan_bindings` | list(object({ ceiling = string, namespace = string })) | The ceilings the plan account holds, bound the same way. |
| `runtime_identities` | map(object({ bindings = list(object({ ceiling = string, namespace = string })), ci_origins = list(string) })) | The runtime identities the deployment's CI jobs act as, by name, a DNS label: the ceilings each one's account holds, bound the same way, and the trusted CI origins whose jobs may act as it, by id. None unless set. |

Lace offers only the cluster's ceilings and checks the choice before the
module runs; a refusal names the rule the choice breaks. A runtime identity is
held to its deployment's ceilings in the namespaces they name, never across
the whole cluster, and trusts only origins an org admin registered for the
deployment.

The variables whose descriptions start "Derived by Lace" are set by Lace.
Lace refuses a Stack that sets any of them:

| Variable | What Lace sets |
|---|---|
| `apply_plan_bindings` | The plan twin of each ceiling of `apply_bindings`, in the same place, as `apply_bindings` is shaped. |
| `deployment_id` | The deployment the role belongs to, which every ServiceAccount's name carries. |
| `machine_accounts` | Each machine account the cluster's connection lists that one of the deployment's connections to the account hosting the cluster may act as; none for a destroy. |
| `ceiling_namespaces` | Each namespace the cluster's ceilings name, the namespaces the deployment may claim; none for a destroy. |

## Outputs

| Output | Value |
|---|---|
| `apply_account` | The name of the apply account, in namespace `lace`. |
| `plan_account` | The name of the plan account, in namespace `lace`. |
| `team_namespaces` | Each namespace in which `apply_bindings` hold a ceiling, sorted. |
| `runtime_identities` | Each runtime identity by name: its account's name in namespace `lace` (`account`) and the origins it trusts, by id (`ci_origins`). |

Lace reads every output off the role Stack's state, and reads none Terraform
marks sensitive, so each states `sensitive = false`.

## Version

This module is at 2.0.1. Its major version is 2
([Semantic Versioning 2.0.0](https://semver.org/): "MAJOR version when you
make incompatible API changes"): Lace requires its output `team_namespaces`
and derives its variables `apply_plan_bindings`, `machine_accounts` and
`ceiling_namespaces`, which no 1.x release has.
