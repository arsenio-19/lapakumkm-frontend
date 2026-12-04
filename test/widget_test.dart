import 'package:flutter_test/flutter_test.dart';
import 'package:lapakumkm/main.dart';

void main() {
  testWidgets('LapakUMKM Home Screen Test', (WidgetTester tester) async {
    await tester.pumpWidget(const LapakUMKM());

    expect(find.text('Selamat datang!'), findsOneWidget);
    expect(find.text('Kategori Pilihan'), findsOneWidget);
    expect(find.text('Produk Pilihan'), findsOneWidget);
    expect(find.text('LapakUMKM'), findsOneWidget);
  });
}