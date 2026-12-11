# PackageYar PRO — database merge audit (2026-12-11)

## Source package
`PackageYar_PRO_source_v9_database_audit(1).zip`

## Merged offline catalogue
- Error entries: 1,185 total.
- Existing reviewed/official entries: 103 retained unchanged.
- Imported extracted error entries: 1,082 unique records added.
- Needs-review status: 1,098 total (the 1,082 imported records plus 16 existing records).
- Unresolved records: 4 preserved separately in `unresolved_entries`; no descriptions were invented.
- Brands: 50, with the original first four priority brands and all 37 existing logo assets preserved.
- Repair guides and educational articles: 255 total (16 existing guides plus 239 extracted articles).

## Deduplication and provenance
- The imported catalogue's two same-key groups were reviewed rather than blindly dropped.
- One same-key group had conflicting descriptions; both descriptions were retained in one record with source variants.
- The `LC` and `-LC-` codes remain distinct because punctuation in codes can be meaningful.
- An exact normalized brand/model/code audit found zero duplicate keys in the final 1,185 active error entries.
- Source names, source page references, original descriptions, editorial notes and technical-review status are retained on imported records.

## Safety and editorial boundary
- Extracted records are marked `needs_review`; extracted articles are marked `source_extracted`.
- No missing causes, repair solutions, safe checks or safety warnings were fabricated.
- The four records without descriptions remain separate and searchable by their explicit review list API only.
- The extracted articles retain their source section, title, content and source.

## App integration
- `PackageYarData.errorEntries()` loads the merged error catalogue.
- `PackageYarData.unresolvedErrorEntries()` exposes the four unresolved records.
- Error search includes source-derived summary and editorial/technical status fields.
- Repair-guide search/detail screens include all 239 extracted articles and show their source section.
- Brand/model catalogue includes imported model strings while preserving existing logo mappings.
- Flutter package version is `1.0.4+5`; native Android Gradle metadata is aligned to `1.0.4` / code `5`.

## Validation
- `python tool/validate_database.py` passes: 1,185 errors, 1,098 needing review, 4 unresolved, 50 brands, 255 guides/articles.
- Duplicate normalized brand/model/code keys: 0.
- Flutter and Dart executables are not installed in the current execution environment. `flutter analyze`, `flutter test`, release APK build and on-device testing remain unverified and must run in GitHub Actions or a Flutter environment.
