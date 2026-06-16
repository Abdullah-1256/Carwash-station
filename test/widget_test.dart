import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets('renders the splash screen', (WidgetTester tester) async {
    Get.testMode = true;
    await tester.pumpWidget(const MyApp());

    expect(find.text(AppStrings.appName), findsWidgets);
    expect(find.text(AppStrings.splashTagline), findsOneWidget);
  });
}
