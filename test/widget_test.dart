import 'package:flutter_test/flutter_test.dart';
import 'package:mini_kitap_katalogu/main.dart';

void main() {
  testWidgets('Mini Kitap Katalogu ana ekrani acilir',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MiniKitapKatalogu());

    expect(find.text('Mini Kitap Kataloğu'), findsOneWidget);
    expect(find.text('Kitap Dünyana Hoş Geldin!'), findsOneWidget);
  });
}