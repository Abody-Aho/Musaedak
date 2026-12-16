import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:musaedak/core/constants/app_constants.dart';
import 'package:musaedak/main.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('App boots with demo badge', (tester) async {
    await tester.pumpWidget(const MusaedakApp());
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(AppConstants.demoBadgeText), findsOneWidget);
  });
}
