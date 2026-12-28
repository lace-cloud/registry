output "this" {
  description = "Each RoleBinding made in a namespace the cluster holds, by <namespace>/<account>:<ceiling>: the whole RoleBinding"
  value       = kubernetes_role_binding_v1.this
}
