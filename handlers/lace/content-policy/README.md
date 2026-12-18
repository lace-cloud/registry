# Content Policy

Blocks a Run, before it applies, when its plan breaks one of your
organization's rules.

- Every organization has it installed, with no Binding. An org admin binds it
  on **Bindings** and writes its rules.
- A rule has a scope (Stacks, a connection, the run kind, resource types), a
  test on the plan (how many resources it adds, changes or destroys, or what an
  attribute is set to), and a severity. Any rule the plan breaks blocks the
  Run; the severity says how grave the break is.
- A Binding can start out observing: each Run records what it would have
  blocked, and nothing is blocked.
- Before rules are saved, Lace replays them over your applied Runs and shows
  which would have been blocked.
  [Policy Author](https://lace.cloud/registry/agent/lace/policy-author) can
  draft a rule from your description.

The [Approval Policy](https://lace.cloud/registry/handler/lace/approval-policy)
decides who must approve a change; this one decides whether it is allowed at
all.

See
[Try a rule before it holds anything](https://lace.cloud/docs/portal/approval-policies#try-a-rule-before-it-holds-anything)
in the guide.
