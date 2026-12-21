module "kubernetes_cluster_role_binding_v1_machine_account" {
  source           = "./kubernetes_cluster_role_binding_v1_machine_account"
  machine_accounts = var.machine_accounts
  namespace        = local.namespace
  this             = module.kubernetes_service_account_v1_this.this
}
module "kubernetes_cluster_role_binding_v1_namespace" {
  source             = "./kubernetes_cluster_role_binding_v1_namespace"
  claimed_namespaces = local.claimed_namespaces
  namespace          = local.namespace
  this               = module.kubernetes_service_account_v1_this.this
}
module "kubernetes_cluster_role_binding_v1_this" {
  source    = "./kubernetes_cluster_role_binding_v1_this"
  bindings  = local.bindings
  namespace = local.namespace
  this      = module.kubernetes_service_account_v1_this.this
}
module "kubernetes_role_binding_v1_this" {
  source     = "./kubernetes_role_binding_v1_this"
  namespace  = local.namespace
  namespaced = local.namespaced
  this       = module.kubernetes_service_account_v1_this.this
}
module "kubernetes_service_account_v1_this" {
  source        = "./kubernetes_service_account_v1_this"
  accounts      = local.accounts
  deployment_id = var.deployment_id
  namespace     = local.namespace
}
moved {
  from = kubernetes_cluster_role_binding_v1.machine_account
  to   = module.kubernetes_cluster_role_binding_v1_machine_account.kubernetes_cluster_role_binding_v1.machine_account
}
moved {
  from = kubernetes_cluster_role_binding_v1.namespace
  to   = module.kubernetes_cluster_role_binding_v1_namespace.kubernetes_cluster_role_binding_v1.namespace
}
moved {
  from = kubernetes_cluster_role_binding_v1.this
  to   = module.kubernetes_cluster_role_binding_v1_this.kubernetes_cluster_role_binding_v1.this
}
moved {
  from = kubernetes_role_binding_v1.this
  to   = module.kubernetes_role_binding_v1_this.kubernetes_role_binding_v1.this
}
moved {
  from = kubernetes_service_account_v1.this
  to   = module.kubernetes_service_account_v1_this.kubernetes_service_account_v1.this
}
