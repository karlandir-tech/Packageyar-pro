# Valtro database review — PackageYar PRO v57

Date: 2026-12-11

## Scope
- Brand: والترو VALTRO
- Models retained: مدل های B5-X5-C2، مدل های G2-R9، مدل G8
- Existing Valtro entries: 31 (7 B5/X5/C2, 8 G2/R9, 16 G8)

## Review decision
No dependable official Valtro technical/service manual was located in this review. Therefore no Valtro code was promoted to verified and no new code was invented. All 31 existing records remain `needs_review`, with their original source and model compatibility preserved. No model-family cross-mapping was performed.

A third-party service page lists a G8 mapping (E1–E8) that conflicts with the existing extracted G8 records (including E1–E8 with different meanings, plus C-series entries). Because this is not a manufacturer document and the mappings conflict, it was treated only as a conflict signal and was not merged into the database. Reference: https://karaj-package.com/valtro/ . A forum discussion also mentions E1 but does not establish a model/board-specific manufacturer definition; it was not used to verify a code.

## Integrity actions
- Updated the Valtro brand note to disclose source limitations and the unresolved third-party conflict.
- Synchronized `error_codes.fa.json` and `brands_models.fa.json` to Android asset locations.
- Version bumped to `1.3.20+51` / Android `versionCode=51`, `versionName=1.3.20`.
- No existing Valtro error records deleted.

## Safety/editorial note
The inherited long-form diagnostic text contains electrical, gas, combustion, flue, and measurement procedures. It remains unverified and should not be presented as an endorsed repair procedure until checked against the exact appliance/PCB documentation by a qualified reviewer.
