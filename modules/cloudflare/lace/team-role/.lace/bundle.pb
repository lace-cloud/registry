
2.0bundle./team-role@0.0.1"†
./team-role@0.0.1ð
./team-role0.0.1"±
x
namestring"fThe role's name, which Lace shows it by. It names nothing in Cloudflare: the role makes nothing there.
î
policies\list(object({
    permission_groups = list(string)
    resources         = map(string)
  }))"The policies each token Lace mints for the team's jobs stays within, each inside the permissions of the account's Lace member: Cloudflare permission group ids and the resources they apply to (the account, a zone, or an R2 bucket for the bucket-item groups).d
identityXThe email of the account's Lace member, as whom every token Lace mints for the team acts^
policiesRThe team's policies, which every token Lace mints for the team's jobs stays within**
this
this@0.0.1
policies
policiesB@

identity

thisidentity

policies

thispoliciesJ8
>= 1.3.

cloudflare 
cloudflare/cloudflare~> 5.29"Ì

this@0.0.1½
this0.0.1"„
j
policies\list(object({
    permission_groups = list(string)
    resources         = map(string)
  }))

identity

policies22
data.cloudflare_user.thisdatacloudflare_userBJ
0
identity$
"
data.cloudflare_user.thisemail

policies
policiesJ'%

cloudflare
cloudflare/cloudflare