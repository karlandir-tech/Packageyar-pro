# PackageYar PRO v97 – CI repair candidate

## Changes
1. Made the four bottom-navigation tabs lazy: only the home tab is built at startup. Search/history/profile tabs are built on first visit and remain mounted afterward. This prevents the home-screen widget test from eagerly triggering the large offline error database and building unrelated screens.
2. Added retry-safe asset Future caching. If an asset read fails transiently, its failed Future is cleared instead of poisoning all later reads.
3. Added a test-only cache reset and reset it before each test, so a failure in one test cannot contaminate later database tests.
4. Kept the offline database and its provenance/status records unchanged.
5. Retained expanded Flutter test reporting in the CI workflow.

## Checks performed here
- ZIP integrity: passed.
- `tool/validate_flutter_only.py`: passed.
- `tool/validate_database.py`: passed (1,747 errors; 72 unresolved records; 52 brands; 257 guides; no duplicate keys).
- Dart/Flutter SDK is not installed in this execution environment. Therefore `flutter analyze`, `flutter test`, and APK build have NOT been run here. The CI workflow must verify these on GitHub Actions.

## Important
This is a repair candidate based on the supplied v96 source and the visible CI failure summary. It is not represented as a successful Flutter test run or a built APK. If CI still fails, the expanded test log will identify the exact remaining assertion/exception.
