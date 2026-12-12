import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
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
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PackageYarApp());

    // The home page intentionally contains an infinite brand-carousel animation.
    // pumpAndSettle can never complete while that animation is active.
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('پکیج‌یار'), findsOneWidget);
    expect(find.text('عیب‌یابی هوشمند'), findsOneWidget);
    expect(find.text('جستجوی خطا'), findsOneWidget);

    // Dispose the animated page explicitly so its ticker and delayed brand rotator stop.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 2700));
  });

  test('offline error database is bundled and readable', () async {
    final entries = await PackageYarData.errorEntries();
    expect(entries.length, 3410);
    expect(entries.any((entry) => entry['brand'].toString().contains('ایران رادیاتور') && entry['code'] == 'E10'), isTrue);
  });

  test('extracted source records are searchable but never marked verified', () async {
    final entries = await PackageYarData.errorEntries();
    final extracted = entries.where((e) => e['status'] == 'needs_review').toList();
    expect(extracted.length, 3410);
    expect(extracted.every((e) => (e['source'] ?? e['source_url'] ?? '').toString().isNotEmpty), isTrue);
    expect(extracted.every((e) => e['status'] == 'needs_review'), isTrue);
  });

  test('error-code sources are branded karland.ir while original extraction origins remain traceable', () async {
    final entries = await PackageYarData.errorEntries();
    expect(entries.length, 3410);
    expect(entries.every((e) => (e['source'] ?? '').toString().isNotEmpty), isTrue);
    expect(entries.every((e) => e['status'] == 'needs_review'), isTrue);
    final allVariants = entries.expand((e) => (e['source_variants'] as List? ?? const []));
    final sourceNames = allVariants.map((v) => (v as Map)['source'].toString()).toSet();
    expect(sourceNames, {'karland.ir'});
    expect(allVariants.every((v) => (v as Map)['origin_source'].toString().isNotEmpty), isTrue);
    expect(allVariants.map((v) => (v as Map)['origin_source']).toSet(), {'برد پکیج', 'عیب‌یابی پکیج'});
    final sourceData = await PackageYarData.sourceOnly();
    expect((sourceData['troubleshooting_apk'] as Map)['records'].length, 1603);
    expect((sourceData['board_package_apk'] as Map)['error_records'].length, 2018);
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
    expect(guides.every((guide) => (guide['source'] ?? '').toString().isNotEmpty), isTrue);
    expect(guides.every((guide) => (guide['id'] ?? '').toString().isNotEmpty), isTrue);
    expect(guides.any((guide) => PackageYarData.matchesGuide(guide, 'ایمنی')), isTrue);
    expect(guides.any((guide) => guide['brand'] == 'لورچ'), isTrue);
  });

  test('source-only database exposes model-linked records and board articles', () async {
    final botanModels = await PackageYarData.sourceModelsForBrand('بوتان');
    expect(botanModels.isNotEmpty, isTrue);
    final firstModel = botanModels.first['name'].toString();
    final errors = await PackageYarData.sourceErrorsForModel('بوتان', firstModel);
    expect(errors.isNotEmpty, isTrue);
    final board = await PackageYarData.boardSectionForBrand('بوتان');
    expect(board, isNotNull);
    expect((board!['error_records'] as List).isNotEmpty, isTrue);
    final lorchBoard = await PackageYarData.boardSectionForBrand('لورچ');
    expect((lorchBoard!['error_records'] as List).length, 24);
    final lorchGroups = await PackageYarData.sourceModelsForBrand('لورچ');
    expect(lorchGroups.any((m) => m['filter_key'] == '__unassigned__'), isTrue);
    final lorchUnassigned = await PackageYarData.sourceErrorsForModel('لورچ', '__unassigned__');
    expect(lorchUnassigned.length, 26);
    expect(
      lorchUnassigned.fold<int>(
        0,
        (total, row) => total + (row['source_variants'] as List).length,
      ),
      47,
    );
    final articles = await PackageYarData.boardRepairArticles('بوتان');
    expect(articles.isNotEmpty, isTrue);
  });

  test('unverified missing brand logo uses the text fallback rather than a broken asset', () async {
    final brands = await PackageYarData.brandEntries();
    final botan = brands.firstWhere((b) => b['name'] == 'بوتان');
    expect(botan['logo_key'], isNull);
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
