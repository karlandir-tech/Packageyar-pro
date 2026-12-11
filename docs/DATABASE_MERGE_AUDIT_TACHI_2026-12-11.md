# Tachi database audit — 2026-12-11

- Existing Tachi records retained; no duplicate records added.
- Type A: 6 error-code records normalized against the Dr Package repair-reference table.
- Type B: 9 error-code records normalized against the same repair-reference table.
- Type C/D/ECO: existing records retained as `needs_review` because public repair references conflict on code semantics.
- Other symptom-only entries retained and not presented as confirmed error codes.
- No official Tachi manual could be independently verified in this pass; all normalized Type A/B rows are `community_reference`, not official.
- Source: https://drpackage.ir/کدهای-خطای-پکیج-تاچی/
- App version: 1.1.6+17 (Android versionCode 17).
