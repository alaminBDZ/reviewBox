import 'package:flutter_test/flutter_test.dart';
import 'package:reviewbox/main.dart';

void main() {
  testWidgets('App loads splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ReviewBoxApp());
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(ReviewBoxApp), findsOneWidget);
  });
}
