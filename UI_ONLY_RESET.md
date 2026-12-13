# PackageYar PRO — UI-only reset

This source snapshot intentionally contains the existing Flutter UI with the legacy technical database removed.

- Legacy database payloads under `assets/database/` have been deleted.
- Legacy database audit/review documents and database validation/generation scripts have been removed.
- `PackageYarData` is now an empty compatibility facade so existing screens can render without loading old records.
- Brand logo assets and the existing UI/theme/navigation code are retained.
- No new technical content is included.

The new JSON schema and SQLite persistence layer have **not** yet been implemented. This is the clean UI-only baseline for that next phase.

Important: this ZIP does not contain Git history. To purge old database blobs from the remote repository history, replace the repository history separately after reviewing this clean snapshot.
