// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dijital_kumbara/main.dart';

void main() {
  testWidgets('Zarf Birikim giriş ve ana ekran testi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ZarfBirikimApp());
    expect(find.text('Zarf Birikim'), findsOneWidget);
    expect(find.text('Giriş Yap'), findsWidgets);
    expect(find.text('Kayıt Ol'), findsOneWidget);

    await tester.ensureVisible(find.text('Doldur'));
    await tester.tap(find.text('Doldur'));
    await tester.pump();

    final girisButonu = find.widgetWithText(FilledButton, 'Giriş Yap');
    await tester.ensureVisible(girisButonu);
    await tester.tap(girisButonu);
    await tester.pumpAndSettle();

    expect(find.text('Kumbaralar'), findsOneWidget);
    expect(find.text('Kurlar'), findsOneWidget);
    expect(find.text('Bülten'), findsOneWidget);
    expect(find.text('Rozetler'), findsOneWidget);
  });
}
