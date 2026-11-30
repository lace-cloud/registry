# Datadog Notifier

Posts a Datadog event with the Run summary after each Run completes, and an event
for each Verdict, Finding or Advisory it observes.
Always records the Verdict `allow`, with a message saying what it posted (or why it skipped) — never gates Run progression.

## Configuration

- `site` (default `us1`) — Datadog region. One of `us1 | us3 | us5 | eu1 | us1-fed`.
- `tags` — static tags appended to every event.
- `alertOnFailure` (default `true`) — when true, Runs that terminate as
  `apply_failed` produce events at `alert_type=error` instead of `info`.

## Hooks

- `post_apply` — fire after an apply or destroy Run reaches a terminal state
  (`apply_succeeded` / `apply_failed`). Filter on `run.kind` to observe only one.

## What it observes

Bound on the `handler`, `scanner` or `agent` producer, it posts one event for
each Event it observes: another Handler's settled Verdict, a Scanner's Finding,
or an Agent's Advisory. The event is titled `Lace <event type>`, its text names
the Event's type and, where the Event holds them, its Verdict, message and Run,
and it is tagged `lace_event:<event type>` and `lace_verdict:<verdict>` beside
the configured `tags`. It is always `alert_type=info`.
