import 'package:flutter_test/flutter_test.dart';
import 'package:kis_app/main.dart';

void main() {
  testWidgets('KIS app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KISApp());

    // Verify the app renders without errors
    expect(find.text('KIS'), findsOneWidget);
  });
}
