import 'package:flutter_test/flutter_test.dart';
import 'package:packageyar_pro/main.dart';
import 'package:packageyar_pro/data/packageyar_database.dart';

void main() {
  testWidgets('PackageYar home screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const PackageYarApp());
    expect(find.text('پکیج‌یار'), findsOneWidget);
    expect(find.text('عیب‌یابی هوشمند'), findsOneWidget);
    expect(find.text('جستجوی خطا'), findsOneWidget);
  });

  test('Butane community records are visible with explicit source provenance', () async {
    final database = await PackageYarDatabase.load();
    final entries = database.searchErrors(brand: 'بوتان');
    expect(entries, isNotEmpty);

    final unofficial = entries.where((entry) =>
        (entry['status'] ?? '').toString().startsWith('community_reference'));
    expect(unofficial, isNotEmpty);

    for (final entry in unofficial) {
      expect((entry['source_title'] ?? '').toString().trim(), isNotEmpty);
      expect((entry['source_page'] ?? '').toString().trim(), isNotEmpty);
      expect((entry['source_display_label'] ?? '').toString().trim(), isNotEmpty);
      expect((entry['community_notice'] ?? '').toString().trim(), isNotEmpty);
      expect(entry['community_reference_urls'], isA<List>());
      expect((entry['community_reference_urls'] as List), isNotEmpty);
    }

    expect(entries.where((entry) =>
        (entry['status'] ?? '').toString() == 'needs_review'), isEmpty);
    expect(entries.where((entry) =>
        (entry['status'] ?? '').toString() == 'needs_technical_review'), isEmpty);
  });

}
