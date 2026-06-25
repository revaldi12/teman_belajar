import 'package:flutter_test/flutter_test.dart';

import 'package:teman_belajar_flutter/main.dart';

void main() {
  testWidgets('Aplikasi Teman Belajar berhasil dibuka', (WidgetTester tester) async {
    await tester.pumpWidget(const TemanBelajarApp());

    expect(find.text('Teman Belajar'), findsWidgets);
  });
}