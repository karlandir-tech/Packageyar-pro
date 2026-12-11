#!/usr/bin/env python3
"""Guardrails for the Flutter-only PackageYar source archive."""
from pathlib import Path
import json
import sys

ROOT = Path(__file__).resolve().parents[1]
errors = []

# There must not be a second, standalone native Android project.
for forbidden in ('app', 'gradle', 'gradlew', 'settings.gradle', 'build.gradle'):
    if (ROOT / forbidden).exists():
        errors.append(f'legacy standalone Android/Kotlin path remains: {forbidden}')

# No checked-in native app source or generated Android host is expected.
for pattern in ('*.kt', '*.java', '*.gradle', '*.gradle.kts'):
    found = list(ROOT.rglob(pattern))
    if found:
        errors.append(f'native/generated source unexpectedly present ({pattern}): ' + ', '.join(str(x.relative_to(ROOT)) for x in found[:8]))

pubspec = ROOT / 'pubspec.yaml'
if not pubspec.is_file():
    errors.append('pubspec.yaml is missing')
else:
    text = pubspec.read_text(encoding='utf-8')
    for required in ('name: packageyar_pro', 'version: 1.3.55+86', 'assets/brands/', 'assets/database/'):
        if required not in text:
            errors.append(f'pubspec.yaml missing expected Flutter configuration: {required}')

workflow = ROOT / '.github/workflows/flutter-apk.yml'
if not workflow.is_file():
    errors.append('Flutter APK GitHub Actions workflow is missing')
else:
    text = workflow.read_text(encoding='utf-8')
    for required in ('flutter build apk --release', 'com.packageyar.pro', 'MainActivity.java', 'flutter test', 'flutter analyze'):
        if required not in text:
            errors.append(f'Flutter APK workflow missing required build guard: {required}')

brands_file = ROOT / 'assets/database/brands_models.fa.json'
if brands_file.is_file():
    data = json.loads(brands_file.read_text(encoding='utf-8'))
    if len(data.get('brands', [])) != 52:
        errors.append(f'expected 52 brands, found {len(data.get("brands", []))}')
else:
    errors.append('brand/model offline database is missing')

if errors:
    print('FAIL: Flutter-only validation')
    for error in errors:
        print(' -', error)
    sys.exit(1)

print('OK: Flutter-only source layout; no standalone Android/Kotlin project;')
print('    Flutter workflow includes identity/MainActivity guards; 52 brands present.')
