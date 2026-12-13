import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:packageyar_pro/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    PackageYarData.resetCacheForTests();
  });

  testWidgets('PackageYar home screen renders without legacy database', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PackageYarApp());
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('پکیج‌یار'), findsOneWidget);
    expect(find.text('عیب‌یابی هوشمند'), findsOneWidget);
    expect(find.text('جستجوی خطا'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 2700));
  });

  test('legacy data facade is empty', () async {
    expect(await PackageYarData.errorEntries(), isEmpty);
    expect(await PackageYarData.brandEntries(), isEmpty);
    expect(await PackageYarData.guideEntries(), isEmpty);
    expect(await PackageYarData.sourceModelsForBrand('بوتان'), isEmpty);
    expect(await PackageYarData.sourceErrorsForModel('بوتان', 'model'), isEmpty);
    expect(await PackageYarData.boardRepairArticles('بوتان'), isEmpty);
    expect(await PackageYarData.boardSectionForBrand('بوتان'), isNull);
  });

  test('search normalization remains available to the UI', () {
    expect(PackageYarData.normalizeSearchText('E۱۰ كد ي'), 'e10 کد ی');
  });
}
