import 'package:flutter_test/flutter_test.dart';
import 'package:foodorderingapp/main.dart';
import 'package:foodorderingapp/core/constants/app_strings.dart';

void main() {
  testWidgets('App splash screen initialization smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our app displays the brand name on the splash screen.
    expect(find.text(AppStrings.appName), findsOneWidget);
  });
}
