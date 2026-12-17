# Incident Opener

Opens an incident when a Scanner finds something serious, and resolves it when
what it found is resolved. Bind it on the `scanner` producer, org-wide. An org
admin installs and binds it.

- A findings batch whose peak severity reaches `minSeverity` opens one incident
  for the install. While that incident is open, later batches link their
  findings at or above the floor to it instead of opening another.
- When every linked finding is resolved, the incident resolves. A resolved
  incident stays resolved, so a recurrence opens the next one.
- It never gates: it records `allow` with a message saying what it did.

## Configuration

- `minSeverity` (default `critical`) — the lowest severity that opens or joins
  an incident. One of `critical | high | medium | low`.
- `assignToUserId` — assign each incident to this person, when they are a
  member of the org.
- `assignToTeamDesignation` — otherwise, assign it to the earliest holder of
  this team designation in the org.

Two Bindings on one install can split the work with a `payloadFilter` (for
example on `scannerName`), each naming its own assignee.

See [Incidents](https://lace.cloud/docs/portal/observatory#incidents) in the guide.
