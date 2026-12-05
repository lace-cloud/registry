# Team Role (system kubernetes)

A Lace team's Kubernetes ServiceAccounts, in a cluster an org admin connected
to Lace.

Only Lace runs this module, as the team's role Stack, and only as the
cluster's anchor: the access an org admin gave Lace with **Connect a cloud
account › Kubernetes cluster**, by applying the Terraform Lace generates for
it. A team admin creates the role from **New connection › Kubernetes**. A
Runner plans the Stack and, once an admin of the team or an org
admin approves, never the person who asked, applies it as the anchor. The
anchor makes every team's ServiceAccounts in the cluster, so the Stack's jobs
run only on Lace's managed Runners or on a Runner an org admin registered for
the whole organization, never on a team's own Runner. The team's connection
then uses `apply_account` and `plan_account`. **Change permissions** on the
connection page starts a new Run on the same Stack, and **Destroy the role**,
after disconnecting, starts a destroy Run.

## What it creates

Every ServiceAccount lives in namespace `lace`, which the anchor made for Lace
when the cluster was connected. Lace mints each token for a ServiceAccount with
a TokenRequest bound to a Secret, and Kubernetes finds that Secret in the
ServiceAccount's own namespace
([kubernetes v1.36.4, `TokenREST.Create`](https://github.com/kubernetes/kubernetes/blob/v1.36.4/pkg/registry/core/serviceaccount/storage/token.go#L86)),
so the ServiceAccount and its Secrets sit together there.

- **The apply account**, `lace/team-<team_id>-apply`, which the team's Runs
  apply as, holding each of `apply_bindings`.
- **The plan account**, `lace/team-<team_id>-plan`, which a plan on a person's
  machine reads as, holding each of `plan_bindings`. Its ceilings only read.

Each binding gives its ServiceAccount one of the cluster's ceilings, the
ClusterRole `lace:ceiling:<ceiling>` an org admin set when connecting the
cluster: in one namespace, as a RoleBinding there, or, with `namespace` null,
across the cluster, as a ClusterRoleBinding. A RoleBinding that names a
ClusterRole grants its permissions inside the RoleBinding's namespace alone
([Using RBAC Authorization](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#rolebinding-and-clusterrolebinding)).
Every binding is named `<ServiceAccount>:<ceiling>`, and a binding listed
twice is made once, so a ServiceAccount holds each ceiling once in each
namespace and once across the cluster.

The anchor holds `bind` on the ceilings alone, and Kubernetes makes a binding
only for a caller that holds `bind` on the role it names or every permission
the role grants
([Restrictions on role binding creation or update](https://kubernetes.io/docs/reference/access-authn-authz/rbac/#restrictions-on-role-binding-creation-or-update)).
So no ServiceAccount this module makes holds more than the ceilings.

None of the ServiceAccounts is ever adopted. An apply that meets one already in
`lace` fails.

The module declares no provider block: the provider reads the cluster's
address, the token Lace mints for the job and the cluster's certificate
authority from `KUBE_HOST`, `KUBE_TOKEN` and `KUBE_CLUSTER_CA_CERT_DATA`
([terraform-provider-kubernetes v3.6.0](https://github.com/hashicorp/terraform-provider-kubernetes/blob/v3.6.0/docs/index.md)).

## Inputs

You set these two when you create the role or change its permissions:

| Variable | Type | What it does |
|---|---|---|
| `apply_bindings` | list(object({ ceiling = string, namespace = string })) | The ceilings the apply account holds, each in a namespace, or across the cluster with `namespace` null. |
| `plan_bindings` | list(object({ ceiling = string, namespace = string })) | The ceilings the plan account holds, bound the same way. |

Lace offers only the cluster's ceilings, and refuses a choice its rules for a
team's role refuse, naming the rule. Each namespace a binding names must
already exist in the cluster.

The variable whose description starts "Derived by Lace" is set by Lace from
the team. Lace refuses a Stack that sets it:

| Variable | What Lace sets |
|---|---|
| `team_id` | The team the role belongs to, which every ServiceAccount's name carries. |

## Outputs

| Output | Value |
|---|---|
| `apply_account` | The name of the apply account, in namespace `lace`. |
| `plan_account` | The name of the plan account, in namespace `lace`. |
