#!/usr/bin/env python3
"""Guardrails for the UI-only PackageYar Flutter source snapshot."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

for forbidden in ('app', 'gradle', 'gradlew', 'settings.gradle', 'build.gradle'):
    if (ROOT / forbidden).exists():
        errors.append(f'legacy standalone Android/Kotlin path remains: {forbidden}')

for pattern in ('*.kt', '*.java', '*.gradle', '*.gradle.kts'):
    found = list(ROOT.rglob(pattern))
    if found:
        errors.append(f'native/generated source unexpectedly present ({pattern}): ' + ', '.join(str(x.relative_to(ROOT)) for x in found[:8]))

pubspec = ROOT / 'pubspec.yaml'
if not pubspec.is_file():
    errors.append('pubspec.yaml is missing')
else:
    text = pubspec.read_text(encoding='utf-8')
    for required in ('name: packageyar_pro', 'assets/brands/'):
        if required not in text:
            errors.append(f'pubspec.yaml missing expected Flutter configuration: {required}')
    if 'assets/database/' in text:
        errors.append('legacy database asset directory is still declared')

if (ROOT / 'assets/database').exists():
    errors.append('legacy database directory still exists')

workflow = ROOT / '.github/workflows/flutter-apk.yml'
if not workflow.is_file():
    errors.append('Flutter APK GitHub Actions workflow is missing')
else:
    text = workflow.read_text(encoding='utf-8')
    for required in ('flutter build apk --release', 'com.packageyar.pro', 'MainActivity.java', 'flutter test', 'flutter analyze'):
        if required not in text:
            errors.append(f'Flutter APK workflow missing required build guard: {required}')

if errors:
    print('FAIL: Flutter-only validation')
    for error in errors:
        print(' -', error)
    sys.exit(1)

print('OK: Flutter UI-only source layout; legacy database payloads removed.')
