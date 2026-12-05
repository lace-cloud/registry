
2.0bundle./team-role@0.0.1"ö
./team-role@0.0.1à
./team-role0.0.1"Í
”
apply_bindingsAlist(object({
    ceiling   = string
    namespace = string
  }))"¼The ceilings the apply account holds, the account the team's Runs apply as: each names one of the cluster's ceilings and the namespace it is held in, or null to hold it across the cluster.
Ê
plan_bindingsAlist(object({
    ceiling   = string
    namespace = string
  }))"tThe ceilings the plan account holds, the account a plan on a person's machine reads as, bound as apply_bindings are.
˜
team_idstring"‚Derived by Lace. The Lace team that owns the role: its two ServiceAccounts are named team-<team_id>-apply and team-<team_id>-plan._
apply_accountNThe name of the ServiceAccount in namespace lace that the team's Runs apply ask
plan_account[The name of the ServiceAccount in namespace lace that a plan on a person's machine reads as*n
this
this@0.0.1"
apply_bindingsapply_bindings 
plan_bindingsplan_bindings
team_id	team_idBR
(
apply_account

thisapply_account
&
plan_account

thisplan_accountJ6
>= 1.3,

kubernetes
hashicorp/kubernetes~> 3.0"˜

this@0.0.1‰
this0.0.1"ã
U
apply_bindingsAlist(object({
    ceiling   = string
    namespace = string
  }))
T
plan_bindingsAlist(object({
    ceiling   = string
    namespace = string
  }))

team_idstring
apply_account
plan_account2‡
0resource.kubernetes_cluster_role_binding_v1.thisresource"kubernetes_cluster_role_binding_v12
metadatas
namek"i
hclb"${kubernetes_service_account_v1.this[each.value.account].metadata[0].name}:${each.value.ceiling}"2q
role_ref*
	api_group
rbac.authorization.k8s.io
kind
ClusterRole 
name"
hcleach.value.role2¦
subject
kind
ServiceAccountX
nameP"N
hclGkubernetes_service_account_v1.this[each.value.account].metadata[0].name%
	namespace"
hcllocal.namespaceB‡"„
hcl}{
    for binding in local.bindings :
    "${binding.account}:${binding.ceiling}" => binding if binding.namespace == null
  }2º
(resource.kubernetes_role_binding_v1.thisresourcekubernetes_role_binding_v12«
metadatas
namek"i
hclb"${kubernetes_service_account_v1.this[each.value.account].metadata[0].name}:${each.value.ceiling}"*
	namespace"
hcleach.value.namespace2q
role_ref*
	api_group
rbac.authorization.k8s.io
kind
ClusterRole 
name"
hcleach.value.role2¦
subject
kind
ServiceAccountX
nameP"N
hclGkubernetes_service_account_v1.this[each.value.account].metadata[0].name%
	namespace"
hcllocal.namespaceB"š
hcl’{
    for binding in local.bindings :
    "${binding.namespace}/${binding.account}:${binding.ceiling}" => binding if binding.namespace != null
  }2Ö
+resource.kubernetes_service_account_v1.thisresourcekubernetes_service_account_v12e
metadata2
name*"(
hcl!"team-${var.team_id}-${each.key}"%
	namespace"
hcllocal.namespaceB"
hcllocal.accounts:M
accountsA"?
hcl8{ apply = var.apply_bindings, plan = var.plan_bindings }:¬
bindingsŸ"œ
hcl”distinct(flatten([
    for account, bindings in local.accounts : [
      for binding in bindings : {
        account   = account
        ceiling   = binding.ceiling
        namespace = binding.namespace
        role      = "lace:ceiling:${binding.ceiling}"
      }
    ]
  ])):
	namespace
laceB®
V
apply_accountE"C
hcl<kubernetes_service_account_v1.this["apply"].metadata[0].name
T
plan_accountD"B
hcl;kubernetes_service_account_v1.this["plan"].metadata[0].nameJ.,

kubernetes
hashicorp/kubernetes~> 3.0