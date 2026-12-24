# Z02-B07 — Invitation lifecycle (proposal, OPEN)

ADR-148, FR-029, 06.36 sections 171–178, B01/B04/B06. No new mail subsystem or settings catalog.

![Lifecycle](images/z02-b07-invitation-lifecycle.svg)

## Clock and delivery
Use the agreed sent_at as first confirmed transport acceptance of the exact immutable message, not preparation or inbox arrival. Transport must supply trustworthy acceptance instant and stable message correlation; unknown stays nonaccepting until reconciled. If unavailable, revoke old generation through fence before new issue; no blind second live link. Snapshot configured positive calendar-day duration and IANA business zone at preparation; default 3. Compute local sent datetime plus N calendar days; nonexistent target local time shift forward by DST gap, ambiguous target choose earlier instant. Persist sent_at, zone, duration, resolved expires_at UTC and timezone rules version; never recompute on retry or setting change. Example America/New_York 2026-03-07 12:00 to March 10 12:00 = 71h; Oct 31 12:00 to Nov 3 12:00 = 73h. Examples only, not platform zone selection. At authoritative acceptance check now < expires_at using trusted server clock after acquiring locks; define this check as admission linearization point for successful local transaction, not client timestamp or transaction start. Clock uncertainty fails closed; exact clock tolerance remains open.

## Ownership and secrets
Tenant Lifecycle owns invitation lifecycle metadata and consumption alongside target/pair coordination in one local transaction; Workforce owns restricted recipient verification and delivery secret records, not authoritative consumption. Opaque 256-bit random token, versioned HMAC verifier, constant-time comparison, binding to invitation/purpose/generation; raw token only in restricted delivery path, encrypted short-lived retry material if required. No raw token in ordinary outbox, logs, audit or analytics. HTTPS, no-store, no-referrer, no third-party resources, remove secret from URL after exchange; GET never consumes. POST protected against CSRF where applicable. Independent email challenge bound to invitation, generation, purpose, verified subject and restricted session; email proof not employment proof. Rate limits and retention require concrete policy.

## Consumption
Workforce issues authenticated, scoped, short-lived verification evidence; Tenant Lifecycle must validate exact binding, current proof and generation under agreed B01 revocation semantics. Signed evidence alone does not solve concurrent revocation; unresolved proof protocol blocks acceptance. Lock target then pair; check current generation, ISSUED, deadline, eligible candidate, historical bootstrap status and reservation. Atomically record ACCEPTED, operation ID, unique acceptance sequence and reservation plus outbox. Competing reservation returns nonterminal busy without consuming link; recheck eligibility on retry. Same operation with same payload returns authoritative outcome only to authorized caller; public replay returns neutral response, no session or role. Final no-effect releases reservation, not consumed invitation. Existing administrator informational branch separate, no bootstrap or grant approval. Reissue freezes pair and resolves/fences pending assignment before revoking old generation; other pairs unaffected. Successful bootstrap invalidates remaining initial invitations by authoritative target guard even before projection updates. Expiry after durable acceptance does not itself cancel assignment. B06 lockdown rejects stale links until evidence reconciled.

## Tests NOT RUN
B07-T01 spring DST; T02 autumn DST; T03 nonexistent local time; T04 ambiguous time; T05 setting/zone change; T06 exact expiry and lock wait; T07 unknown send; T08 duplicate send; T09 GET scanner; T10 wrong proof binding; T11 concurrent acceptance; T12 lost response; T13 reissue race; T14 final refusal; T15 existing administrator; T16 restored consumed link; T17 secret leakage; T18 proof revocation race. Trace Z02-SEC-01–12 and IT-03/04/08/11/16/20. OPEN: actual transport contract, proof revocation, key lifecycle, clock tolerance, schema and verification. No normative changes.

## Open technical issues

Transport, proof revocation, keys, clock and enforcement remain open.


Transport acceptance evidence must bind invitation ID, generation and immutable message correlation to the first confirmed acceptance instant. Conflicting confirmations or missing authoritative time leave issuance closed; retry must not extend expiry. A PREPARED invitation has no confirmed sent_at or expires_at. The isolated SQL sketch enforces that local invariant but is not a production migration.
