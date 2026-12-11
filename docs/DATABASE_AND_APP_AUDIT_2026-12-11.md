# PackageYar PRO – source stabilization audit (v91, 2026-12-11)

## Verified source structure
- Flutter project, offline asset loaders for error codes, brands/models, and repair guides.
- `assets/database/` is declared in `pubspec.yaml` and loaded by `PackageYarData` in `lib/main.dart`.
- Brand cards support text fallback when a logo is not mapped.

## Current canonical database counts
- Active error / indicator records: **1,747**.
- Unresolved records preserved for review: **72**.
- Brands: **52**.
- Repair guides / extracted learning items: **257**.
- Active error status distribution: `verified_from_official_manual` 549, `verified` 110, `community_reference` 450, `needs_review` 638.
- Guide status distribution: `verified` 2, `source_extracted` 252, `needs_review` 3.
- Brand records with logo keys: **36**.
- Butan records: **144** (34 official-manual-backed, 110 community references).

## Important interpretation
- Repeated brand+code pairs are not automatically duplicates. The current dataset has 199 brand/code groups with multiple rows (506 rows in those groups); examples such as E.C.A CONFEO PREMIX vs PROTEUS PREMIX have distinct model scopes and distinct sources. No byte-identical full error records were found.
- Six brand catalogue entries currently have no model list. They must not be presented as having confirmed model coverage.
- 72 unresolved records remain explicitly marked `needs_review`; they must not be converted into active repair instructions without model/source reconciliation.
- `source_extracted` guide status means extracted from source material, not technically verified.

## Defects found in this audit
- `test/widget_test.dart` contained stale hard-coded expectations from an older dataset: 1,192 errors, 50 brands, 255 guides, 4 unresolved rows, old Butan counts, and 37 logos. These contradicted the current canonical JSON files.
- Previous audit text in this file and README also contained stale counts (including 1,743 errors / 71 unresolved and older brand/logo counts).
- There are no byte-identical full-record duplicates, but a future deduplication pass must use brand + code + compatible model scope + source provenance, not brand + code alone.

## Verification boundary
- `python tool/validate_database.py`: passed; 1,747 active errors, 72 unresolved, 52 brands, 257 guides; no duplicate keys according to the validator's scoped key logic.
- ZIP integrity: passed (`testzip` returned no error); 158 archive entries.
- Flutter SDK is not installed in this execution environment. `flutter analyze`, `flutter test`, release APK build, and on-device checks have **not** been run. The test expectations have been synchronized with the inspected JSON data, but Flutter test execution remains pending.
- APK is not included and has not been built.
