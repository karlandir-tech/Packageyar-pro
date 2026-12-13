# PackageYar PRO – model navigation update

- Brand selection now opens the registered model list for that brand.
- Selecting a model now opens a dedicated model hub instead of jumping directly to error codes.
- The model hub exposes error codes, troubleshooting/repair guides, parts, board repair, and training/manual sections.
- Error records are filtered by the exact selected brand and model.
- Structured guides are shown only when both brand and the exact model are listed in the guide's `models` field. Empty sections explain that no matching record exists instead of substituting content from another model.
- Existing database files and source records were not deleted or rewritten.

Validation limitation: this environment does not have the Flutter/Dart SDK, so `flutter analyze`, tests, and APK compilation have not been run. The repository's GitHub Actions workflow is available to perform those checks and build the APK after this update is pushed.
