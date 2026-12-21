
2.0bundle./team-role@0.0.1"ò

./team-role@0.0.1Ü

./team-role0.0.1"›	
x
namestring"fThe role's name, which Lace shows it by. It names nothing in Cloudflare: the role makes nothing there.
Ë
policiesÖlist(object({
    groups = list(object({
      name = string
      id   = string
      read = object({
        name = string
        id   = string
      })
    }))
    resource = object({
      kind         = string
      zoneId       = optional(string)
      bucket       = optional(string)
      jurisdiction = optional(string)
    })
  }))"ãThe policies each token Lace mints for the team's jobs stays within, each inside the permissions of the account's Lace member, as Lace resolves them from the account's ceiling: each permission group by name, with the id Cloudflare mints a token with and the read group it pairs with (null for a group with none), and the one resource they apply to: the account (kind account), a zone (kind zone, zoneId) or an R2 bucket for the bucket-item groups (kind bucket, bucket, jurisdiction).q
identityeThe Cloudflare user id of the account's Lace member, as whom every token Lace mints for the team acts^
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
cloudflare/cloudflare~> 5.29h"Ç

this@0.0.1¸
this0.0.1"€
å
policiesÖlist(object({
    groups = list(object({
      name = string
      id   = string
      read = object({
        name = string
        id   = string
      })
    }))
    resource = object({
      kind         = string
      zoneId       = optional(string)
      bucket       = optional(string)
      jurisdiction = optional(string)
    })
  }))

identity

policies22
data.cloudflare_user.thisdatacloudflare_userBG
-
identity!

data.cloudflare_user.thisid

policies
policiesJ'%

cloudflare
cloudflare/cloudflareh