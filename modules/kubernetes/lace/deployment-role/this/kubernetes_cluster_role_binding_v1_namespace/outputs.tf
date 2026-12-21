output "namespace" {
  description = "The deployment's claim on each namespace it claims, by the namespace's name: the whole ClusterRoleBinding"
  value       = kubernetes_cluster_role_binding_v1.namespace
}
