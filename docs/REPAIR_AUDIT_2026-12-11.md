# PackageYar PRO repair audit — 2026-12-11

## Confirmed defects in the inspected source/APK

1. `repair_guides.fa.json` was bundled but `PackageYarData` had no loader for it, so the 16 guides were not accessible through the app's data layer.
2. The repair-guide and repair-training sections displayed generic placeholder text instead of the available guide records.
3. The generic module-section screen displayed a search field and status chips even where no data was connected; those controls did not filter content.
4. The checked source had inconsistent version metadata: `pubspec.yaml` was `1.0.1+2`, while the repository-level Android Gradle file was `1.0.0` / code 1. The Flutter CI workflow generates `android/` when absent, so the pubspec version is the build version source in that workflow.
5. The Butan brand has no `logo_key` and the archive has no Butan logo PNG. The UI therefore falls back to a text tile; this is not silently mapped to another brand's logo.

## Changes in this repair package

- Added cached offline loading for `repair_guides.fa.json`.
- Added Persian/Arabic digit and text-normalized search across guide title, brand, model, symptoms, diagnostic steps, repair guidance, safety and source.
- Connected the existing `راهنمای تعمیر` and `آموزش تعمیرات` sections to the 16 guide records, with a detail page for each guide.
- Displayed guide provenance states separately: `verified`, `source_extracted`, and `needs_review`.
- Removed non-functional search and status controls from generic placeholder sections; retained search only where it filters real data.
- Improved symptom display to show readable bullet points.
- Bumped Flutter version to `1.0.2+3` and repository Android Gradle metadata to version name `1.0.2`, version code `3`.
- Strengthened the database validator for guide required fields, statuses, list types and unique IDs; added a guide loader/search test.

## Data limitations intentionally not concealed

- Current active catalogue: 103 error records, 38 brands, 16 repair guides.
- Error-record statuses: 76 `verified`, 11 `verified_from_official_manual`, 16 `needs_review`.
- Guide statuses: 1 `verified`, 14 `source_extracted`, 1 `needs_review`.
- Only 6 of 38 brands have populated model lists.
- 37 brand logo PNGs exist for 38 brands; Butan is the unmatched brand and has no logo asset in this source package.
- The larger extracted draft catalogue is not merged: its own metadata labels it `draft_extracted_and_linked_not_technically_verified`, and it includes duplicate keys and records requiring review. It must not be presented as verified data.

## Validation

`python tool/validate_database.py` passes against the three active JSON files and brand assets. Flutter/Dart are not installed in the current container, so `flutter analyze`, `flutter test`, and release APK compilation still need to run in GitHub Actions before this package can be called build-verified.
