# Detective

Reads back from an incident to what came before it.

- It starts when someone presses **Investigate** on an incident, or asks the
  timeline why in the portal's assistant or in a chat client connected to Lace.
- Of an incident or a question about a Stack, it reads the Runs, cost
  anomalies, drift, policy denials and failing Handlers behind it.
- It writes one Advisory, at Trace, that cites what it read.
- Read-only; it never gates a Run.

See [Incidents](https://lace.cloud/docs/portal/observatory#incidents) in the
guide, and
[How far back Lace's Agents read](https://lace.cloud/docs/plans#how-far-back-lace-s-agents-read)
for connecting a chat client.
