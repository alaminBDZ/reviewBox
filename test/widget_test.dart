import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reviewbox/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App loads splash screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ReviewBoxApp());

    // Let the splash screen's 1.8s session check finish, then rebuild with
    // the resulting state before asserting.
    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pump();

    expect(find.byType(ReviewBoxApp), findsOneWidget);
    expect(find.text('ReviewBox'), findsOneWidget);
  });
}
