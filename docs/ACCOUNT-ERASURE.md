# Account erasure procedure — development checklist

The admin panel's Review data action is read-only. It counts directly associated database rows in 23 categories. It is not a complete export or deletion procedure.

## Before implementing or executing deletion

1. Verify the requester's control of the account using a suitable secure process; never ask for the password by email. Record the request and its scope without retaining unnecessary personal data. Do not treat moderation bans as deletion requests.
2. Review whether specific records must be retained for a lawful, documented reason. Respond to the requester through the confirmed contact.
3. Inventory all direct and indirect database references, including chat read cursors, party ownership/memberships, schedule ownership/followers, reports involving other users, and likes of screenshots owned by the account. The current schema does not declare foreign keys, so cascading deletion cannot be assumed.
4. Inventory server files: `saves/ynolarp-slots/<uuid>/`, legacy `saves/<game>/<uuid>.osd`, `screenshots/<uuid>/` and `screenshots/temp/<uuid>/`. Review log entries, any external integrations and backups separately. Never accept arbitrary filesystem paths from a browser.
5. Define safe session revocation and concurrency handling. A live session or pending upload must not recreate data during deletion. Do not delete the operator's or another protected administrator's account from the moderation interface.
6. Implement an explicit confirmation, transaction for database changes, and a recoverable filesystem workflow. If a stage fails, report the failure accurately; do not claim erasure completed.
7. Test on a disposable account in an isolated database and file directory, including an account with saves, social records, chat references and an active session. Check unauthorized requests, administrator protection, repeat requests, concurrent uploads and failure recovery. Do not test irreversible deletion against existing player accounts.
8. Define the handling of deleted data in backups (configured rotation: 14 days) and restoration so deleted accounts are not silently restored. Document retention exceptions and user-facing response procedures.

## Status

On 2026-12-12, the maintainer reported that Review data successfully returned database counts for a test account from the deployed beta. Permanent deletion, file inventory, account recovery/export, and complete request-handling procedures have not yet been implemented or verified. The privacy notice remains a draft.
