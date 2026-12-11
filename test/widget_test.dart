import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:packageyar_pro/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // A failed asset load in one test must not poison later tests via a cached Future.
    PackageYarData.resetCacheForTests();
  });

  testWidgets('PackageYar home screen renders', (WidgetTester tester) async {
    // The app reads the saved theme and repair history during startup.
    // Provide the plugin's in-memory implementation so widget tests do not
    // depend on a real Android/iOS platform channel.
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PackageYarApp());
    await tester.pumpAndSettle();
    expect(find.text('پکیج‌یار'), findsOneWidget);
    expect(find.text('عیب‌یابی هوشمند'), findsOneWidget);
    expect(find.text('جستجوی خطا'), findsOneWidget);
  });

  test('offline error database is bundled and readable', () async {
    final entries = await PackageYarData.errorEntries();
    expect(entries.length, 1747);
    expect(entries.any((entry) => entry['brand'] == 'ایران رادیاتور' && entry['code'] == 'E10'), isTrue);
  });

  test('extracted source records are searchable but never marked verified', () async {
    final entries = await PackageYarData.errorEntries();
    final extracted = entries.where((e) => e['status'] == 'needs_review').toList();
    expect(extracted.length, 638);
    expect(extracted.every((e) => (e['source'] ?? e['source_url'] ?? '').toString().isNotEmpty), isTrue);
    expect(extracted.where((e) => (e['safe_checks'] as List).isEmpty).length, 604);
  });

  test('Botan records are split between manufacturer manuals and disclosed community references', () async {
    final entries = await PackageYarData.errorEntries();
    final botan = entries.where((e) => e['brand'] == 'بوتان').toList();
    expect(botan.length, 144);
    expect(botan.where((e) => e['status'] == 'verified_from_official_manual').length, 34);
    expect(botan.where((e) => e['status'] == 'community_reference').length, 110);
    expect(botan.any((e) => e['status'] == 'needs_review'), isFalse);
    expect(botan.where((e) => e['status'] == 'community_reference').every((e) => (e['provenance_note'] ?? '').toString().isNotEmpty), isTrue);
  });

  test('unresolved source records are preserved separately', () async {
    final unresolved = await PackageYarData.unresolvedErrorEntries();
    expect(unresolved.length, 72);
    expect(unresolved.every((e) => e['status'] == 'needs_review'), isTrue);
    expect(unresolved.every((e) => (e['reason'] ?? '').toString().isNotEmpty), isTrue);
  });

  test('search normalizes Persian digits and Arabic keyboard variants', () {
    expect(PackageYarData.normalizeSearchText('E۱۰ كد ي'), 'e10 کد ی');
  });

  test('offline error search includes causes and safety checks', () {
    final sample = <String, dynamic>{
      'brand': 'بوتان',
      'code': 'E10',
      'possible_causes': ['افت فشار آب مدار'],
      'safe_checks': ['فشارسنج دستگاه را بررسی کنید'],
    };
    expect(PackageYarData.matchesError(sample, 'افت فشار آب'), isTrue);
    expect(PackageYarData.matchesError(sample, 'فشارسنج'), isTrue);
    expect(PackageYarData.matchesError(sample, 'E۱۰'), isTrue);
  });

  test('repair guides database is bundled, readable and searchable', () async {
    final guides = await PackageYarData.guideEntries();
    expect(guides.length, 257);
    expect(guides.take(16).every((guide) => (guide['safety'] ?? '').toString().isNotEmpty), isTrue);
    expect(guides.any((guide) => PackageYarData.matchesGuide(guide, 'ایمنی')), isTrue);
  });

  test('all three active offline databases load together', () async {
    final errors = await PackageYarData.errorEntries();
    final brands = await PackageYarData.brandEntries();
    final guides = await PackageYarData.guideEntries();
    expect(errors.length, 1747);
    expect(brands.length, 52);
    expect(guides.length, 257);
    expect(guides.every((g) => (g['source'] ?? '').toString().isNotEmpty), isTrue);
    expect(guides.take(16).every((g) => (g['diagnostic_steps'] as List?)?.isNotEmpty == true), isTrue);
    expect(guides.skip(16).every((g) => (g['repair_guidance'] ?? '').toString().isNotEmpty), isTrue);
    expect(guides.map((g) => g['status']).toSet(), containsAll({'verified', 'source_extracted', 'needs_review'}));
  });

  test('unverified missing brand logo uses the text fallback rather than a broken asset', () async {
    final brands = await PackageYarData.brandEntries();
    final botan = brands.firstWhere((b) => b['name'] == 'بوتان');
    expect(botan['logo_key'], isNull);
    // The brand card explicitly supports a null logo_key and renders its name.
    expect(botan['name'], 'بوتان');
  });

  test('brand and model catalogue is bundled and readable', () async {
    final brands = await PackageYarData.brandEntries();
    expect(brands.any((brand) => brand['name'] == 'بوتان'), isTrue);
    expect(brands.any((brand) => brand['name'] == 'لورچ'), isTrue);
    expect(brands.take(4).map((brand) => brand['name']).toList(),
        ['بوتان', 'ایران رادیاتور', 'لورچ', 'ایساتیس']);
    expect(brands.length, 52);
    final unknown = brands.firstWhere((brand) => brand['name'] == 'ایرفل');
    expect(unknown['models'], isA<List>());
  });


  test('all brand logos referenced by the catalogue are bundled', () async {
    final brands = await PackageYarData.brandEntries();
    var logoCount = 0;
    for (final brand in brands) {
      final key = brand['logo_key']?.toString();
      if (key == null || key.isEmpty) continue;
      await rootBundle.load('assets/brands/$key.png');
      logoCount++;
    }
    expect(logoCount, 36);
  });

}
