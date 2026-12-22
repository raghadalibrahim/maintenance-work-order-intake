# Maintenance Work Order Intake

**Goal** — Give a small maintenance team a consistent way to separate actionable requests from messages that require clarification.

~~~text
Labeled Gmail message → Extract site and issue
  → Check active site and permitted sender in PostgreSQL
  → Store a draft or review record
  → Verify the saved message ID and summarize the batch
~~~

**Example** — A listed manager reports a leak at SITE-01. The workflow creates a draft. A report containing two different site codes goes to manual review.

**Human responsibility** — Confirm identity, urgency and access arrangements before scheduling work.
