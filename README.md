# Maintenance Work Order Intake

Turn labeled Gmail requests into internal work order drafts. The workflow checks the site code and sender against a PostgreSQL directory. Incomplete requests and unrecognized senders go to a review queue. A dispatcher decides what happens next.

## Workflow screenshot

![Maintenance Work Order Intake Workflow](1.png)

> The screenshot shows the original Arabic workflow. The downloadable workflow uses English node names, instructions and results.

## Setup

1. Run [setup.sql](setup.sql) in a dedicated PostgreSQL database. It creates the site directory, sender list and intake log. Use a separate test environment first.
2. Register each site and its permitted lowercase sender addresses. The following example uses fictional data.

~~~sql
INSERT INTO maintenance_sites (site_code, site_name)
VALUES ('SITE-01', 'Demo building');

INSERT INTO maintenance_site_senders (site_code, sender_email)
VALUES ('SITE-01', 'manager@example.com');
~~~

3. Import [workflow.json](workflow.json) into n8n. Connect Gmail in **Receive Maintenance Emails** and PostgreSQL in **Store Draft or Review Record**. Keep the query parameter mapping intact.
4. In **Parse Maintenance Request**, assign a unique, stable mailboxKey for each inbox sharing this database. Changing it changes the duplicate check.
5. Create the Gmail label **n8n-maintenance** and configure a filter to apply it to incoming maintenance requests. The trigger checks labeled inbox messages every minute, including read and unread mail, with up to ten results per poll. Attachments are excluded.
6. Replace the sample sender with a test address you control. Test with fictional requests before activating the workflow.

## Example request

Send a plain-text message with the subject **Kitchen sink leak** and this body:

~~~text
Site: SITE-01
Water is leaking under the kitchen sink near the entrance.
~~~

Alternatively, include **[Site: SITE-01]** in the subject. Supply a description of 12 to 4,000 characters in the new message body. The parser stops at recognized reply or forwarding markers. The full plain-text body must fit within 12,000 characters.

## Review results

| Scenario | Expected outcome |
| --- | --- |
| Active site, listed sender and valid description | draft |
| Missing site, conflicting codes or unknown sender | needs_review |
| Automatic reply or no readable text | needs_review |
| Same Gmail message processed again in the same mailbox | Original record retained |
| Missing Gmail message ID | No row saved. Batch flagged for review. |
| Database response cannot be confirmed | save_unconfirmed. Inspect the database before retrying. |

Check the latest records with a read-only query.

~~~sql
SELECT recorded_at, state, reason, site_code, source_url
FROM maintenance_intake
ORDER BY recorded_at DESC
LIMIT 20;
~~~

The workflow processes one message at a time. It checks for unconfirmed writes and missing IDs at the end of the batch. A failed batch may contain successful writes. Check the original Gmail message in the correct account before acting. Replaying a saved message preserves the first decision even after directory changes.

## Limits and verification

The workflow creates internal records only. It does not dispatch technicians, send replies or assess urgency. Use a separate monitored channel for emergencies.

Local tests covered parsing, error handling and workflow connections. A SQLite simulation checked replay, concurrent inserts and review routing. Gmail and native PostgreSQL integration still require a live test.

[Project summary](PROJECT_SUMMARY.md) · [Security policy](SECURITY.md) · [MIT license](LICENSE)
