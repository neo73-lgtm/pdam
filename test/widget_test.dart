import 'package:flutter_test/flutter_test.dart';
import 'package:pdam1/main.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PdamApp());
    expect(find.text('PDAM Digital'), findsOneWidget);
  });
}
