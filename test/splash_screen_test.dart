import 'package:delivery_boy/core/constants/app_routes.dart';
import 'package:delivery_boy/core/localization/app_translations.dart';
import 'package:delivery_boy/core/services/session_service.dart';
import 'package:delivery_boy/presentation/screens/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => '.dart_tool/test_storage');
    await GetStorage.init();
  });

  for (final size in const [Size(320, 568), Size(360, 780), Size(800, 1280)]) {
    testWidgets('splash fits $size, animates in, then opens login',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue =
          2; // largest phone font
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);
      await GetStorage().erase();
      Get.put(SessionService());

      await tester.pumpWidget(GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('en', 'US'),
        initialRoute: AppRoutes.splash,
        getPages: [
          GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
          GetPage(name: AppRoutes.login, page: () => const Text('login page')),
        ],
      ));
      double opacity() => tester
          .widget<Opacity>(find
              .ancestor(of: find.text('Pickup'), matching: find.byType(Opacity))
              .first)
          .opacity;
      expect(opacity(), 0);
      await tester.pump(const Duration(milliseconds: 1200));
      expect(opacity(), 1);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Field Executive'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('login page'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      Get.reset();
    });
  }
}
