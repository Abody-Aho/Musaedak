import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:musaedak/core/constants/app_constants.dart';
import 'package:musaedak/main.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  tearDown(() => Get.reset());

  testWidgets('Jaib home boots with demo badge, balance and Musaedak service',
      (tester) async {
    await tester.pumpWidget(const MusaedakApp());
    await tester.pumpAndSettle(const Duration(milliseconds: 600));

    expect(find.text(AppConstants.demoBadgeText), findsOneWidget);
    expect(find.text('مساء الخير'), findsOneWidget);
    expect(find.text(AppConstants.demoCustomerName), findsOneWidget);
    expect(find.text('مساعدك'), findsOneWidget);
    expect(find.text('وضع المساعد'), findsOneWidget);
  });
}
