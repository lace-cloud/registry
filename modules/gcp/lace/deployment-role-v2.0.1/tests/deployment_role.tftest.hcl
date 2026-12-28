# Plans of the module's resources (`./this`), and plans of the module's root for its outputs,
# against a mocked provider: no project and no credential. `terraform test` runs it from the
# module's root, each run's `module` block naming the module it runs, and a run with none
# running the root; the file's `variables` pass to every run, and a run's own add to them or
# override them (https://developer.hashicorp.com/terraform/language/tests and
# https://developer.hashicorp.com/terraform/language/tests/mocking, fetched
# 2026-12-17T03:00Z; mocking needs Terraform 1.7.0 or later). The file's `variables` are those
# the root and `./this` both declare; a root run adds the root's own.
#
# `./this` calls one module per managed resource. An assert reads a called module through its
# outputs: in an expression `module.<name>.<attribute>` is that module's output of that name
# (terraform v1.14.0 internal/addrs/parse_ref.go:334-344, fetched 2026-12-17T03:02Z).

mock_provider "google" {}

variables {
  project_id      = "acme-prod"
  roles           = ["roles/run.admin"]
  observer_roles  = ["roles/logging.viewer"]
  planner_roles   = ["roles/run.viewer"]
  executor_member = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000001:executor"
  planner_member  = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000001:planner"
}

# A role that names no accounts: every role and observer role is held by the executor's
# principal set, every planner role by the planner's, and nothing else. Breaks when a role is
# granted to a member no token of the role federates as, and when a role a Run applies with is
# granted to the member a plan reads as.
run "sets_hold_the_roles" {
  command = plan
  module {
    source = "./this"
  }
  assert {
    condition     = toset(keys(module.google_project_iam_member_executor.executor)) == toset(["roles/logging.viewer", "roles/run.admin"])
    error_message = "The executor's member holds other project roles than roles and observer_roles."
  }
  assert {
    condition     = module.google_project_iam_member_executor.executor["roles/run.admin"].member == var.executor_member && module.google_project_iam_member_executor.executor["roles/logging.viewer"].member == var.executor_member
    error_message = "roles and observer_roles are not granted to the executor's principal set."
  }
  assert {
    condition     = toset(keys(module.google_project_iam_member_planner.planner)) == toset(["roles/run.viewer"])
    error_message = "The planner's member holds other project roles than planner_roles."
  }
  assert {
    condition     = module.google_project_iam_member_planner.planner["roles/run.viewer"].member == var.planner_member
    error_message = "planner_roles are not granted to the planner's principal set."
  }
}

# The same role, planned at the module's root: its outputs name the executor's set and no
# read account. Breaks when Lace would record another identity than the set the role's
# grants are made to, or a read account for a role that names none.
run "sets_hold_the_roles_outputs" {
  command = plan
  variables {
    name          = "deployer"
    org_id        = "org_0b6f2a4e1c3d4e5f8a9b0c1d2e3f4a5b"
    deployment_id = "0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b"
  }
  assert {
    condition     = output.identity == var.executor_member && output.read_account == null
    error_message = "A role naming no accounts outputs another identity than its executor set, or a read account."
  }
}

# A role that names accounts: the write account holds roles and observer_roles, the read
# account planner_roles. Breaks when a role is granted to a set while the role's jobs act as
# the accounts.
run "accounts_hold_the_roles" {
  command = plan
  module {
    source = "./this"
  }
  variables {
    accounts = {
      read  = "deployer-read@acme-prod.iam.gserviceaccount.com"
      write = "deployer-write@acme-prod.iam.gserviceaccount.com"
    }
  }
  assert {
    condition     = module.google_project_iam_member_executor.executor["roles/run.admin"].member == "serviceAccount:deployer-write@acme-prod.iam.gserviceaccount.com" && module.google_project_iam_member_executor.executor["roles/logging.viewer"].member == "serviceAccount:deployer-write@acme-prod.iam.gserviceaccount.com"
    error_message = "roles and observer_roles are not granted to the write account."
  }
  assert {
    condition     = module.google_project_iam_member_planner.planner["roles/run.viewer"].member == "serviceAccount:deployer-read@acme-prod.iam.gserviceaccount.com"
    error_message = "planner_roles are not granted to the read account."
  }
}

# The same role, planned at the module's root: its outputs name both accounts. Breaks when
# Lace would record another identity than the write account, or miss the read account, so
# the role's jobs would act otherwise than as the accounts its grants are made to.
run "accounts_hold_the_roles_outputs" {
  command = plan
  variables {
    name          = "deployer"
    org_id        = "org_0b6f2a4e1c3d4e5f8a9b0c1d2e3f4a5b"
    deployment_id = "0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b"
    accounts = {
      read  = "deployer-read@acme-prod.iam.gserviceaccount.com"
      write = "deployer-write@acme-prod.iam.gserviceaccount.com"
    }
  }
  assert {
    condition     = output.identity == "deployer-write@acme-prod.iam.gserviceaccount.com" && output.read_account == "deployer-read@acme-prod.iam.gserviceaccount.com"
    error_message = "A role naming accounts outputs another identity than its write account, or another read account."
  }
}

# The root's provider configuration, read from its file. The mock provider above stands in for
# the module's own `provider "google"` block in every run: a provider the test passes in is an
# external provider of the plan (terraform v1.15.8 internal/moduletest/graph/plan.go:134,
# fetched 2026-12-20T22:45Z), added to the graph first, and the configuration's block of the
# same address is then not added (internal/terraform/transform_provider.go:19-28, :531,
# :607-620), so no plan here shows the block, and the file is what a Run's Terraform reads.
# `file` reads relative to the directory `terraform test` runs in, the module's root
# (internal/terraform/evaluate.go:101), and is not one of the functions a plan leaves unknown
# (internal/lang/functions.go:20-24). Breaks when the block turns batching back on or is
# removed, so the provider joins the grants it makes at the same time into one request, which
# Google refuses when its roles sit on two of the anchor's lists; and when the block sets
# anything else, which the Runner's environment for the anchor sets.
run "each_grant_is_its_own_request" {
  command = plan
  variables {
    name          = "deployer"
    org_id        = "org_0b6f2a4e1c3d4e5f8a9b0c1d2e3f4a5b"
    deployment_id = "0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b"
  }
  assert {
    condition     = file("${path.module}/providers.tf") == <<-EOT
      provider "google" {
        batching {
          enable_batching = false
        }
      }
    EOT
    error_message = "The root's provider configuration is not batching off alone: the provider may join grants on two of the anchor's lists into one request Google refuses, or set what the Runner's environment sets."
  }
}
