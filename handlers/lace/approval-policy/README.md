# Approval Policy

Decides, before a Run applies, whether it goes ahead, is recorded for review,
waits for approval or is blocked.

- A new organization has it bound gating, org-wide, with one rule that lets
  every Run apply and records it. An org admin tightens it on **Bindings**.
- Each rule has a scope (Stacks, connections, run kinds, resource types),
  conditions on the plan, the Stack or the actor, and what it asks for:
  nothing, a record for review, one approver, or several in steps. A rule can
  also block the Run outright.
- The person who started a Run never decides it, unless the rule allows it.
- A rule's emergency path, off by default, lets org admins and the Emergency
  Approvers of the Run's team for the Run's environment decide too, and lets
  anyone who may decide approve at once, with a note.
- Before rules are saved, Lace replays them over your applied Runs and shows
  which would have waited or been blocked.
  [Policy Author](https://lace.cloud/registry/agent/lace/policy-author) can
  draft a rule from your description.

See [The approval policy](https://lace.cloud/docs/portal/approval-policies) in
the guide.
