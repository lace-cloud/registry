# Plans of the module against a mocked provider: no project and no credential.
# `terraform test` runs it from the module's root, each run's `state_key` the state it
# keeps, so a run per role Stack keeps a state of its own
# (https://developer.hashicorp.com/terraform/language/tests and
# https://developer.hashicorp.com/terraform/language/tests/mocking, fetched
# 2026-12-08T18:06Z; mocking needs Terraform 1.7.0 or later).

mock_provider "google" {}

variables {
  name            = "deployer"
  org_id          = "org_0b6f2a4e1c3d4e5f8a9b0c1d2e3f4a5b"
  team_id         = "0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b"
  project_id      = "acme-prod"
  roles           = ["roles/run.admin"]
  observer_roles  = ["roles/logging.viewer"]
  planner_roles   = ["roles/run.viewer"]
  executor_member = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000001:executor"
  planner_member  = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000001:planner"
}

# A role that names no accounts: every project role goes to a principal set, and the
# outputs name the executor's set and no read account. Breaks when the module makes an
# account again (its email would be the identity) or grants a role to a member no
# token of the role federates as.
run "sets_hold_the_roles" {
  command = plan
  assert {
    condition     = google_project_iam_member.executor["roles/run.admin"].member == var.executor_member && google_project_iam_member.executor["roles/logging.viewer"].member == var.executor_member
    error_message = "roles and observer_roles are not granted to the executor's principal set."
  }
  assert {
    condition     = google_project_iam_member.planner["roles/run.viewer"].member == var.planner_member
    error_message = "planner_roles are not granted to the planner's principal set."
  }
  assert {
    condition     = output.identity == var.executor_member && output.read_account == null
    error_message = "A role naming no accounts outputs another identity than its executor set, or a read account."
  }
}

# A role that names accounts: the write account holds roles and observer_roles, the read
# account planner_roles, and the outputs name both. Breaks when a role is granted to a
# set while the role's jobs act as the accounts, or the outputs miss an account.
run "accounts_hold_the_roles" {
  command = plan
  variables {
    accounts = {
      read  = "deployer-read@acme-prod.iam.gserviceaccount.com"
      write = "deployer-write@acme-prod.iam.gserviceaccount.com"
    }
  }
  assert {
    condition     = google_project_iam_member.executor["roles/run.admin"].member == "serviceAccount:deployer-write@acme-prod.iam.gserviceaccount.com" && google_project_iam_member.executor["roles/logging.viewer"].member == "serviceAccount:deployer-write@acme-prod.iam.gserviceaccount.com"
    error_message = "roles and observer_roles are not granted to the write account."
  }
  assert {
    condition     = google_project_iam_member.planner["roles/run.viewer"].member == "serviceAccount:deployer-read@acme-prod.iam.gserviceaccount.com"
    error_message = "planner_roles are not granted to the read account."
  }
  assert {
    condition     = output.identity == "deployer-write@acme-prod.iam.gserviceaccount.com" && output.read_account == "deployer-read@acme-prod.iam.gserviceaccount.com"
    error_message = "A role naming accounts outputs another identity than its write account, or another read account."
  }
}

# Two roles of one team on the same project roles, each in its own state with its own
# principal sets: taking the first role's roles away plans the removal of its own members
# alone, and the second role's state still holds its own. Breaks when the module grants
# a member two roles share, so one role's destroy would take the other's grants.
run "first_role" {
  state_key = "first_role"
}

run "second_role" {
  state_key = "second_role"
  variables {
    executor_member = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000002:executor"
    planner_member  = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000002:planner"
  }
}

run "first_role_removed" {
  state_key = "first_role"
  command   = plan
  variables {
    roles          = []
    observer_roles = []
    planner_roles  = []
  }
  assert {
    condition     = length(google_project_iam_member.executor) == 0 && length(google_project_iam_member.planner) == 0
    error_message = "The first role keeps a grant after its roles are taken away."
  }
}

run "second_role_kept" {
  state_key = "second_role"
  command   = plan
  variables {
    executor_member = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000002:executor"
    planner_member  = "principalSet://iam.googleapis.com/projects/123456789012/locations/global/workloadIdentityPools/lace/attribute.lace_role/0b6f2a4e-1c3d-4e5f-8a9b-0c1d2e3f4a5b:stk_00000000000000000000000000000002:planner"
  }
  assert {
    condition     = google_project_iam_member.executor["roles/run.admin"].member == var.executor_member && google_project_iam_member.planner["roles/run.viewer"].member == var.planner_member
    error_message = "The second role's grants changed with the first role's."
  }
}
