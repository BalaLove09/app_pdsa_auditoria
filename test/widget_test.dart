import 'package:flutter_test/flutter_test.dart';
import 'package:pdsa_app/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const PdsaApp());
    expect(find.byType(PdsaApp), findsOneWidget);
  });
}