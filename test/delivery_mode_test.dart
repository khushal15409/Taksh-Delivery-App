import 'dart:convert';

import 'package:delivery_boy/core/constants/app_routes.dart';
import 'package:delivery_boy/core/services/delivery_mode_service.dart';
import 'package:delivery_boy/core/services/online_status_service.dart';
import 'package:delivery_boy/core/services/session_service.dart';
import 'package:delivery_boy/core/network/api_client.dart';
import 'package:delivery_boy/data/models/user_model.dart';
import 'package:delivery_boy/data/repository/auth_repository.dart';
import 'package:delivery_boy/data/repository/profile_repository.dart';
import 'package:delivery_boy/presentation/screens/auth/auth_controller.dart';
import 'package:delivery_boy/presentation/screens/auth/login_screen.dart';
import 'package:delivery_boy/data/repository/shipment_repository.dart';
import 'package:delivery_boy/presentation/screens/home/home_screen.dart';
import 'package:delivery_boy/presentation/screens/home/quick/quick_flow_controller.dart';
import 'package:delivery_boy/presentation/screens/home/quick/quick_home_screen.dart';
import 'package:delivery_boy/presentation/widgets/app_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// The Quick / Standard switch, with a made-up server behind the real screens.
void main() {
  late String serverType; // delivery_men.order_type
  late List<String>? serverModes;
  late bool refuse;
  late List<String> calls;
  late int pending;

  Map<String, dynamic> modes() => {
        'order_type': serverType,
        if (serverModes != null) 'available_modes': serverModes,
        if (serverModes?.length == 2) 'pending_quick_orders': pending,
      };

  Future<http.Response> server(http.Request request) async {
    final path = request.url.path;
    calls.add('${request.method} $path');
    Map<String, dynamic> data = {};
    if (path.endsWith('/switch-mode')) {
      if (refuse) {
        return http.Response(
            jsonEncode({'success': false, 'message': 'Not enabled'}), 403);
      }
      serverType =
          jsonDecode(request.body)['mode'] == 'quick' ? 'express' : 'normal';
      data = modes();
    } else if (path.endsWith('/delivery-man/profile')) {
      data = {'id': 1, 'name': 'Ravi', 'is_online': false, ...modes()};
    } else if (path.contains('/delivery/quick/orders')) {
      data = {'orders': [], 'summary': {}};
    } else {
      data = {
        'orders': [],
        'delivery_man': {'name': 'Ravi'},
        'order_type_counts': {'all': 0}
      };
    }
    return http.Response(jsonEncode({'success': true, 'data': data}), 200);
  }

  UserModel login(String type, List<String> available) => UserModel.fromJson({
        'delivery_man': {
          'id': 1,
          'name': 'Ravi',
          'mobile_number': '9000000001',
          'order_type': type,
          'available_modes': available,
        },
        'token': 'tok',
      });

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => '.dart_tool/test_storage');
    await GetStorage.init();
  });

  Future<void> start(WidgetTester tester, UserModel user) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final api = ApiClient(baseUrl: 'https://test.local/api', client: MockClient(server));
    Get.put(SessionService(), permanent: true).saveSession(user);
    Get.put(api, permanent: true);
    Get.lazyPut(() => ProfileRepository(apiClient: api), fenix: true);
    Get.lazyPut(() => ShipmentRepository(apiClient: api), fenix: true);

    await tester.pumpWidget(GetMaterialApp(
      initialRoute: '/start',
      getPages: [
        GetPage(name: '/start', page: () => const SizedBox()),
        ...AppRoutes.routes.where((r) => r.name != AppRoutes.splash),
      ],
    ));
    DeliveryModeService.openHome();
    await tester.pumpAndSettle();
  }

  /// Taps a segment of the switch and answers its confirmation.
  Future<void> choose(WidgetTester tester, String mode, {String answer = 'Yes, Switch'}) async {
    await tester.tap(find.text(mode));
    await tester.pumpAndSettle();
    expect(find.text('Switch to $mode?'), findsOneWidget);
    await tester.tap(find.text(answer));
    await tester.pumpAndSettle();
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 4)); // let a snackbar go
    await tester.pumpAndSettle();
    OnlineStatusService.instance.reset();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    Get.reset();
  }

  setUp(() {
    serverType = 'normal';
    serverModes = ['quick', 'standard'];
    refuse = false;
    calls = [];
    pending = 0;
  });

  testWidgets('a rider set up for both switches there and back', (tester) async {
    pending = 2;
    await start(tester, login('normal', ['quick', 'standard']));
    final session = Get.find<SessionService>();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // quick orders waiting

    await choose(tester, 'Quick');
    expect(find.byType(QuickHomeScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(serverType, 'express');
    expect(session.token, 'tok');
    expect(tester.takeException(), isNull);
    final first = Get.find<QuickFlowController>()..totalOrders.value = 99;

    await choose(tester, 'Standard');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(serverType, 'normal');

    await choose(tester, 'Quick');
    final second = Get.find<QuickFlowController>();
    expect(identical(first, second), isFalse); // nothing left from before
    expect(second.totalOrders.value, 0);
    expect(tester.takeException(), isNull);

    // The next app start opens the same mode, still logged in.
    final stored = UserModel.fromJson(
        jsonDecode(GetStorage().read<String>('user_data')!));
    expect(stored.isQuickFlow, isTrue);
    expect(stored.canSwitchMode, isTrue);
    expect(stored.token, 'tok');
    await stop(tester);
  });

  testWidgets('cancelling the confirmation changes nothing', (tester) async {
    await start(tester, login('normal', ['quick', 'standard']));
    await choose(tester, 'Quick', answer: 'Cancel');
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.byType(Switch)); // online / offline
    await tester.pumpAndSettle();
    expect(find.text('Go Online?'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5)); // outside the popup
    await tester.pumpAndSettle();
    expect(calls.where((c) => c.startsWith('POST')), isEmpty);
    await stop(tester);
  });

  testWidgets('quick logout asks first, then ends the session', (tester) async {
    serverType = 'express';
    await start(tester, login('express', ['quick', 'standard']));
    final quick = Get.find<QuickFlowController>();

    quick.confirmLogout();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(Get.find<SessionService>().isLoggedIn, isTrue);

    Get.lazyPut(() => AuthRepository(apiClient: Get.find<ApiClient>()), fenix: true);
    Get.lazyPut(() => AuthController(), fenix: true);
    quick.confirmLogout();
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(Get.find<SessionService>().isLoggedIn, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await stop(tester);
  });

  testWidgets('one-mode riders see no switch and their own home', (tester) async {
    serverType = 'express';
    serverModes = ['quick'];
    await start(tester, login('express', ['quick']));
    expect(find.byType(QuickHomeScreen), findsOneWidget);
    expect(find.byType(DeliveryModeSwitch), findsOneWidget);
    expect(find.text('Standard'), findsNothing);
    await stop(tester);

    serverType = 'normal';
    serverModes = ['standard'];
    await start(tester, login('normal', ['standard']));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Quick'), findsNothing);
    await stop(tester);
  });

  testWidgets('a refused switch stays on the same screen', (tester) async {
    refuse = true;
    await start(tester, login('normal', ['quick', 'standard']));
    await choose(tester, 'Quick');
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Not enabled'), findsOneWidget);
    expect(Get.find<SessionService>().user!.isQuickFlow, isFalse);
    await stop(tester);
  });

  testWidgets('a rider logged in before the update gets the switch', (tester) async {
    await start(tester, login('normal', const []));
    expect(find.text('Quick'), findsOneWidget); // learned from the profile call
    await stop(tester);
  });

  testWidgets('a server without the new fields changes nothing', (tester) async {
    serverModes = null;
    await start(tester, login('normal', const []));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Quick'), findsNothing);
    expect(Get.find<SessionService>().token, 'tok');
    await stop(tester);
  });
}
