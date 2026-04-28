import 'package:flutter_test/flutter_test.dart';
import 'package:app_pdsa_auditoria/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const PdsaApp());
    expect(find.byType(PdsaApp), findsOneWidget);
  });
}