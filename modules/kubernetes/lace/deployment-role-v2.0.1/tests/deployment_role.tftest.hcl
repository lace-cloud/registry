# Plans and applies of the module's resources (`./this`), and a plan of the module's root for
# its variables' checks, against a mocked provider: no
# cluster and no credential. `terraform test` runs it from the module's root, each run's
# `module` block naming the module it runs and each `state_key` the state it keeps, so a
# run per role Stack keeps a state of its own; `override_data` gives the cluster's
# namespaces (https://developer.hashicorp.com/terraform/language/tests and
# https://developer.hashicorp.com/terraform/language/tests/mocking, fetched
# 2026-12-08T18:06Z; mocking needs Terraform 1.7.0 or later).
#
# `./this` calls one module per managed resource. An `override_data` target names the data
# source by its module's path, as in the mocking page's
# `target = module.credentials.data.aws_s3_object.data_bucket`
# (https://developer.hashicorp.com/terraform/language/tests/mocking, fetched
# 2026-12-16T16:54Z). An assert reads a called module through its outputs: in an expression
# `module.<name>.<attribute>` is that module's output of that name (terraform v1.14.0
# internal/addrs/parse_ref.go:335-344, fetched 2026-12-16T16:54Z).

mock_provider "kubernetes" {}

# Two deployments' role Stacks whose apply accounts both hold a ceiling in namespace shared: each
# claims it with a binding named for its own apply account, in its own state, and one
# leaving the namespace removes its own claim alone. Breaks when a claim's name drops the
# deployment, so two deployments' claims on one namespace would name one binding and touch
# each other.
run "first_deployment_claims_shared" {
  state_key = "first_deployment"
  module {
    source = "./this"
  }
  variables {
    deployment_id       = "0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b"
    apply_bindings      = [{ ceiling = "deployer", namespace = "shared" }]
    apply_plan_bindings = []
    plan_bindings       = []
    machine_accounts    = []
    ceiling_namespaces  = ["shared"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["shared"] }
  }
  assert {
    condition     = module.kubernetes_cluster_role_binding_v1_namespace.namespace["shared"].metadata[0].name == "team-0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b-apply:namespace:shared"
    error_message = "The first deployment's claim on shared is not named for its apply account."
  }
  assert {
    condition     = module.kubernetes_cluster_role_binding_v1_namespace.namespace["shared"].role_ref[0].name == "lace:namespace:shared"
    error_message = "The first deployment's claim on shared binds another role than shared's name role."
  }
}

run "second_deployment_claims_shared" {
  state_key = "second_deployment"
  module {
    source = "./this"
  }
  variables {
    deployment_id       = "7d8e9f0a-1b2c-4d3e-9f4a-5b6c7d8e9f0a"
    apply_bindings      = [{ ceiling = "deployer", namespace = "shared" }]
    apply_plan_bindings = []
    plan_bindings       = []
    machine_accounts    = []
    ceiling_namespaces  = ["shared"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["shared"] }
  }
  assert {
    condition     = module.kubernetes_cluster_role_binding_v1_namespace.namespace["shared"].metadata[0].name == "team-7d8e9f0a-1b2c-4d3e-9f4a-5b6c7d8e9f0a-apply:namespace:shared"
    error_message = "The second deployment's claim on shared is not named for its apply account."
  }
}

run "first_deployment_leaves_shared" {
  state_key = "first_deployment"
  module {
    source = "./this"
  }
  variables {
    deployment_id       = "0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b"
    apply_bindings      = []
    apply_plan_bindings = []
    plan_bindings       = []
    machine_accounts    = []
    ceiling_namespaces  = ["shared"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["shared"] }
  }
  assert {
    condition     = length(module.kubernetes_cluster_role_binding_v1_namespace.namespace) == 0
    error_message = "The first deployment still claims shared after its role left it."
  }
}

run "second_deployment_still_claims_shared" {
  command   = plan
  state_key = "second_deployment"
  module {
    source = "./this"
  }
  variables {
    deployment_id       = "7d8e9f0a-1b2c-4d3e-9f4a-5b6c7d8e9f0a"
    apply_bindings      = [{ ceiling = "deployer", namespace = "shared" }]
    apply_plan_bindings = []
    plan_bindings       = []
    machine_accounts    = []
    ceiling_namespaces  = ["shared"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["shared"] }
  }
  assert {
    condition     = module.kubernetes_cluster_role_binding_v1_namespace.namespace["shared"].metadata[0].name == "team-7d8e9f0a-1b2c-4d3e-9f4a-5b6c7d8e9f0a-apply:namespace:shared"
    error_message = "The second deployment lost its claim on shared when the first deployment left it."
  }
}

# Apply bindings in namespaces x and y while the cluster holds x alone: both claims, and the
# RoleBinding in x alone; once y exists, the next plan adds the RoleBinding in y. Breaks
# when a role's apply fails on the deployment's own namespace not yet made, and when a claim
# waits on the namespace it lets the deployment make.
run "claims_before_the_namespace_exists" {
  state_key = "two_namespaces"
  module {
    source = "./this"
  }
  variables {
    deployment_id = "3c4d5e6f-7a8b-4c9d-8e0f-1a2b3c4d5e6f"
    apply_bindings = [
      { ceiling = "deployer", namespace = "x" },
      { ceiling = "deployer", namespace = "y" },
    ]
    apply_plan_bindings = []
    plan_bindings       = []
    machine_accounts    = []
    ceiling_namespaces  = ["x", "y"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["x"] }
  }
  assert {
    condition     = toset(keys(module.kubernetes_cluster_role_binding_v1_namespace.namespace)) == toset(["x", "y"])
    error_message = "The role does not claim both of its namespaces."
  }
  assert {
    condition     = toset(keys(module.kubernetes_role_binding_v1_this.this)) == toset(["x/apply:deployer"])
    error_message = "The role makes a RoleBinding in a namespace the cluster does not hold, or none in x."
  }
  assert {
    condition     = output.team_namespaces == tolist(["x", "y"])
    error_message = "The role outputs other namespaces than those its apply bindings name."
  }
}

run "binds_in_the_namespace_once_it_exists" {
  command   = plan
  state_key = "two_namespaces"
  module {
    source = "./this"
  }
  variables {
    deployment_id = "3c4d5e6f-7a8b-4c9d-8e0f-1a2b3c4d5e6f"
    apply_bindings = [
      { ceiling = "deployer", namespace = "x" },
      { ceiling = "deployer", namespace = "y" },
    ]
    apply_plan_bindings = []
    plan_bindings       = []
    machine_accounts    = []
    ceiling_namespaces  = ["x", "y"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["x", "y"] }
  }
  assert {
    condition     = toset(keys(module.kubernetes_role_binding_v1_this.this)) == toset(["x/apply:deployer", "y/apply:deployer"])
    error_message = "The plan after y exists does not add the RoleBinding in y."
  }
}

# A runtime identity release bound in namespace apps and trusting one origin: its account
# team-<deployment_id>-run-release with its RoleBinding in apps, no claim, and the identity output
# with its account and origins. Breaks when a runtime identity's account is named apart from
# the name Lace reads back (`runtimeAccountName`), when it is given the apply account's
# claims, and when its output drops the origins it trusts.
run "makes_a_runtime_identity" {
  command   = plan
  state_key = "runtime_identity"
  module {
    source = "./this"
  }
  variables {
    deployment_id       = "9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d"
    apply_bindings      = []
    apply_plan_bindings = []
    plan_bindings       = []
    runtime_identities = {
      release = {
        bindings   = [{ ceiling = "deployer", namespace = "apps" }]
        ci_origins = ["tco_release"]
      }
    }
    machine_accounts   = []
    ceiling_namespaces = ["apps"]
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["apps"] }
  }
  assert {
    condition     = module.kubernetes_service_account_v1_this.this["run-release"].metadata[0].name == "team-9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d-run-release"
    error_message = "The runtime identity's account is not named team-<deployment_id>-run-release."
  }
  assert {
    condition     = toset(keys(module.kubernetes_role_binding_v1_this.this)) == toset(["apps/run-release:deployer"])
    error_message = "The runtime identity's account holds no RoleBinding in apps, or another."
  }
  assert {
    condition     = length(module.kubernetes_cluster_role_binding_v1_namespace.namespace) == 0
    error_message = "The role claims a namespace for a runtime identity's binding."
  }
  assert {
    # `==` holds only between values of one type (https://developer.hashicorp.com/terraform/language/expressions/operators),
    # and the output's type is the module's, not a literal's, so the two are compared as the JSON each encodes to.
    condition     = jsonencode(output.runtime_identities) == jsonencode({ release = { account = "team-9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d-run-release", ci_origins = ["tco_release"] } })
    error_message = "The role outputs the runtime identity otherwise than by its account and origins."
  }
}

# A runtime identity named outside a DNS label. Breaks when the module makes an account
# whose name Lace reads as no deployment's account, or none Kubernetes admits.
run "refuses_a_runtime_identity_named_outside_a_dns_label" {
  command = plan
  variables {
    deployment_id       = "9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d"
    apply_bindings      = []
    apply_plan_bindings = []
    plan_bindings       = []
    runtime_identities = {
      Release = { bindings = [], ci_origins = [] }
    }
  }
  expect_failures = [var.runtime_identities]
}

# An apply binding of a ceiling the cluster holds across the cluster, in namespace payments,
# which no ceiling names: its RoleBinding in payments, and no claim. Breaks when a role
# claims a namespace whose role the cluster's connection never makes, so its apply is
# refused the binding and the role cannot be applied.
run "binds_in_a_namespace_no_ceiling_names_without_a_claim" {
  command   = plan
  state_key = "across_the_cluster"
  module {
    source = "./this"
  }
  variables {
    deployment_id       = "5e6f7a8b-9c0d-4e1f-8a2b-3c4d5e6f7a8b"
    apply_bindings      = [{ ceiling = "reader", namespace = "payments" }]
    apply_plan_bindings = []
    plan_bindings       = []
    machine_accounts    = []
    ceiling_namespaces  = ["shared"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["payments", "shared"] }
  }
  assert {
    condition     = toset(keys(module.kubernetes_role_binding_v1_this.this)) == toset(["payments/apply:reader"])
    error_message = "The role makes no RoleBinding in payments for the ceiling it binds there."
  }
  assert {
    condition     = length(module.kubernetes_cluster_role_binding_v1_namespace.namespace) == 0
    error_message = "The role claims payments, a namespace no ceiling names."
  }
  assert {
    condition     = output.team_namespaces == tolist(["payments"])
    error_message = "The role outputs other namespaces than those its apply bindings name."
  }
}

# A deployment's role with an apply binding in payments, its plan twin there and one machine
# account, builder: the plan identity's account, its RoleBinding to the plan twin, and each
# claim binding the apply account and the plan identity.
run "claims_bind_the_apply_account_and_its_plan_identity" {
  state_key = "plan_identity"
  module {
    source = "./this"
  }
  variables {
    deployment_id       = "2d4f6a8c-0e1f-4a2b-9c3d-4e5f6a7b8c9d"
    apply_bindings      = [{ ceiling = "deployer", namespace = "payments" }]
    apply_plan_bindings = [{ ceiling = "deployer:dry-run", namespace = "payments" }]
    plan_bindings       = []
    machine_accounts    = ["builder"]
    ceiling_namespaces  = ["payments"]
    runtime_identities  = {}
  }
  override_data {
    target = module.kubernetes_role_binding_v1_this.data.kubernetes_all_namespaces.this
    values = { namespaces = ["payments"] }
  }
  # Breaks when the plan identity's account is named otherwise than the apply account's
  # name, then -plan: Lace reads no output for it and mints a Runner's plan a token for
  # that name, so the plan would find no account.
  assert {
    condition     = module.kubernetes_service_account_v1_this.this["apply-plan"].metadata[0].name == "${output.apply_account}-plan"
    error_message = "The plan identity's account is not named for the apply account, then -plan."
  }
  # Breaks when the plan identity holds no plan twin where the apply account holds the
  # ceiling, or holds the ceiling itself, so a Runner's plan reads nothing there or holds
  # the apply's writes.
  assert {
    condition     = toset(keys(module.kubernetes_role_binding_v1_this.this)) == toset(["payments/apply:deployer", "payments/apply-plan:deployer:dry-run"])
    error_message = "The role does not bind the apply account to deployer and its plan identity to deployer's plan twin in payments, and nothing else."
  }
  assert {
    condition     = module.kubernetes_role_binding_v1_this.this["payments/apply-plan:deployer:dry-run"].role_ref[0].name == "lace:ceiling:deployer:dry-run"
    error_message = "The plan identity's RoleBinding in payments binds another role than deployer's plan twin."
  }
  # Breaks when the plan identity holds no claim on a namespace, so a Runner's dry run of
  # what the apply makes there is refused by the cluster's rules the apply passes.
  assert {
    condition = [for subject in module.kubernetes_cluster_role_binding_v1_namespace.namespace["payments"].subject : subject.name] == [
      "team-2d4f6a8c-0e1f-4a2b-9c3d-4e5f6a7b8c9d-apply",
      "team-2d4f6a8c-0e1f-4a2b-9c3d-4e5f6a7b8c9d-apply-plan",
    ]
    error_message = "The claim on payments does not bind the apply account and its plan identity."
  }
  # Breaks when the plan identity holds no claim on a machine account, so a Runner's dry
  # run of a machine the apply runs as that account is refused.
  assert {
    condition = [for subject in module.kubernetes_cluster_role_binding_v1_machine_account.machine_account["builder"].subject : subject.name] == [
      "team-2d4f6a8c-0e1f-4a2b-9c3d-4e5f6a7b8c9d-apply",
      "team-2d4f6a8c-0e1f-4a2b-9c3d-4e5f6a7b8c9d-apply-plan",
    ]
    error_message = "The claim on machine account builder does not bind the apply account and its plan identity."
  }
}
