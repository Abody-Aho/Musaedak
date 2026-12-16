import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'core/constants/app_constants.dart';
import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/demo_watermark_banner.dart';
import 'routes/app_pages.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MusaedakApp());
}

class MusaedakApp extends StatelessWidget {
  const MusaedakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '${AppConstants.appName} - ${AppConstants.hostWalletName}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      locale: const Locale('ar', 'YE'),
      fallbackLocale: const Locale('ar'),
      supportedLocales: const [Locale('ar', 'YE'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialBinding: AppDependencies(),
      initialRoute: AppPages.initial,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: DemoWatermarkBanner(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
