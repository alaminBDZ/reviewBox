import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reviewbox/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App loads splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ReviewBoxApp());

    // Let the splash screen's 3.25s opening animation finish, then rebuild
    await tester.pump(const Duration(milliseconds: 3300));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewBoxApp), findsOneWidget);
    expect(find.text('ReviewBox'), findsWidgets);
  });
}
