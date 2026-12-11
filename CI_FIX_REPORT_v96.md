# PackageYar PRO v96 – CI test repair

Changes made from the v95 source supplied in this conversation:

1. Wrapped all five `ListTile` instances in transparent `Material` widgets. This fixes Flutter's ink-splash assertion when a `ListTile` is placed inside a decorated card/container.
2. Changed the CI test command to `flutter test --reporter expanded` so any remaining test failure reports its full test name and exception in the Actions log.

Validation performed in this environment:
- ZIP integrity: passed.
- `tool/validate_database.py`: passed (1,747 error entries, 72 unresolved entries, 52 brands, 257 guides).
- `tool/validate_flutter_only.py`: passed (Flutter-only source layout).
- Static data assertions checked against JSON: all expected counts/order/status totals in the current test file match the bundled JSON.

Not performed here:
- Flutter Analyze, Flutter tests, and APK build. Flutter/Dart SDK is not installed in this execution environment. GitHub Actions must execute these checks after this source is pushed.
