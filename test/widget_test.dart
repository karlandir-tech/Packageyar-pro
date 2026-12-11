import 'package:flutter_test/flutter_test.dart';
import 'package:packageyar_pro/main.dart';

void main() {
  testWidgets('PackageYar home screen renders without framework errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PackageYarApp());
    expect(find.text('پکیج‌یار'), findsOneWidget);
    expect(find.text('عیب‌یابی هوشمند'), findsOneWidget);
    expect(find.text('جستجوی خطا'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
