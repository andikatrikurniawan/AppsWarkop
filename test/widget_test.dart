import 'package:flutter_test/flutter_test.dart';
import 'package:apps_warkop/main.dart';

void main() {
  testWidgets('AppsWarkop smoke test - renders welcome screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const AppsWarkop());

    // Verify that branding text exists on started screen
    expect(find.text('WARUNG DAYAT'), findsOneWidget);
  });
}
