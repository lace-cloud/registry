
2.0bundle./team-role@0.0.1"º
./team-role@0.0.1¤
./team-role0.0.1"¨
«
accounts3object({
    read  = string
    write = string
  })"éTwo service accounts an org admin made in the project for this role alone: `write`, which holds roles and observer_roles, and `read`, which holds planner_roles. Null where the role names none, and the team's principal sets hold them.
Ò
executor_memberstring"´Derived by Lace. The principal set of the role's executor identity in the organization's workload identity pool: it holds roles and observer_roles where the role names no accounts.
}
namestring"kThe role's name, which Lace shows it by. It names nothing in Google Cloud: the role makes no account there.
}
observer_roleslist(string)"[Derived by Lace. The project roles Lace's own reads of the project need, held beside roles.
O
org_idstring";Derived by Lace. The Lace organization the team belongs to.
Å
planner_memberstring"¨Derived by Lace. The principal set of the role's planner identity in the organization's workload identity pool: it holds planner_roles where the role names no accounts.
«
planner_roleslist(string)"‰Derived by Lace. The read roles a plan holds: the metadata a plan's refresh reads, and a content read only where one of roles carries it.
…

project_idstring"mDerived by Lace. The Google Cloud project an org admin connected, where the role's project roles are granted.
i
roleslist(string)"PThe project roles the team's Runs apply with, each inside the project's ceiling.
G
team_idstring"2Derived by Lace. The Lace team that owns the role.š
identityWho the team's Runs apply as: the write account's email where the role names accounts, else the principal set of the team's executor identity„
read_accounttThe read account's email, which a plan on a person's machine reads as, where the role names accounts; null otherwise*è
this
this@0.0.1
accounts
accounts$
executor_memberexecutor_member"
observer_rolesobserver_roles"
planner_memberplanner_member 
planner_rolesplanner_roles

project_id
project_id
rolesrolesBH

identity

thisidentity
&
read_account

thisread_accountJ.
>= 1.3$
google
hashicorp/google~> 7.0"‰	

this@0.0.1ú
this0.0.1"Š
?
accounts3object({
    read  = string
    write = string
  })

executor_memberstring
 
observer_roleslist(string)

planner_memberstring

planner_roleslist(string)


project_idstring

roleslist(string)

identity
read_account2æ
+resource.google_project_iam_member.executorresourcegoogle_project_iam_member"%
member"
hcllocal.write_member"
project
project_id"
role"
hcl
each.valueB5"3
hcl,toset(concat(var.roles, var.observer_roles))2Ð
*resource.google_project_iam_member.plannerresourcegoogle_project_iam_member"$
member"
hcllocal.read_member"
project
project_id"
role"
hcl
each.valueB!"
hcltoset(var.planner_roles):i
read_memberZ"X
hclQvar.accounts == null ? var.planner_member : "serviceAccount:${var.accounts.read}":l
write_member\"Z
hclSvar.accounts == null ? var.executor_member : "serviceAccount:${var.accounts.write}"B 
T
identityH"F
hcl?var.accounts == null ? var.executor_member : var.accounts.write
H
read_account8"6
hcl/var.accounts == null ? null : var.accounts.readJ&$
google
hashicorp/google~> 7.0