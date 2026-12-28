output "machine_account" {
  description = "The deployment's claim on each machine account it may run the cluster's machines as, by the account's name: the whole ClusterRoleBinding"
  value       = kubernetes_cluster_role_binding_v1.machine_account
}
