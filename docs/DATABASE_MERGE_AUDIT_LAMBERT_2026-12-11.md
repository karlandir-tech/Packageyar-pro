# Lambert database merge audit — 2026-12-11

- Baseline: PackageYar PRO source v54 (Shafie Sazeh Shargh reviewed).
- Added 27 official-manual error/status records for LAMBERT LPY 24Fi, 28Fi, 33Fi, 42Fi and 45Fi.
- Source: Baymak official LAMBERT LPY installation/user manual 300033517, Rev.03, 04.05.2020, printed page 18, section 7.1.
- The manual lists 13 E-codes and 14 F-codes; the records are scoped only to LPY models.
- Existing 17 Lambert LED/digital rows were preserved as needs_review because their mappings differ from the LPY manual and cannot be generalized across generations.
- Lambert ATTIVO 24 LN was not merged in this pass; its separate official manual uses a different code table and should be handled in a model-specific pass.
- No APK was built.
