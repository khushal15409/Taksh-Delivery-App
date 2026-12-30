import 'package:get/get.dart';

import '../../data/models/user_model.dart';
import '../../presentation/screens/home/quick/quick_flow_controller.dart';
import '../constants/app_constants.dart';
import '../constants/app_routes.dart';
import '../network/api_client.dart';
import 'session_service.dart';

/// The Quick / Standard switch of a rider whose center set him up for both.
///
/// The server keeps the mode (it gives quick orders on its own only to riders who are in
/// Quick), so the app changes screen only after the server accepted the change.
class DeliveryModeService extends GetxService {
  final isBusy = false.obs;

  static DeliveryModeService get instance => Get.isRegistered<DeliveryModeService>()
      ? Get.find<DeliveryModeService>()
      : Get.put(DeliveryModeService(), permanent: true);

  SessionService get _session => Get.find<SessionService>();

  Future<void> switchTo(String mode) async {
    final token = _session.token;
    if (token == null || isBusy.value || mode == _session.user?.activeMode) {
      return;
    }

    isBusy.value = true;
    _session.modeChanges++; // a profile read started before this is out of date
    try {
      final res = await Get.find<ApiClient>().post(
          AppConstants.switchModeEndpoint,
          body: {'mode': mode},
          token: token);
      // Logged out (or in as someone else) while waiting: nothing to change here.
      if (_session.token != token) return;

      if (res is Map && res['success'] == true && res['data'] is Map) {
        _session.modeChanges++;
        _session.applyModes(res['data'] as Map);
        openHome();
      } else {
        final message = (res is Map ? res['message'] : null)?.toString();
        if (message != 'SESSION_EXPIRED') {
          Get.snackbar('Delivery mode', message ?? 'Could not change the mode',
              snackPosition: SnackPosition.BOTTOM);
        }
      }
    } finally {
      isBusy.value = false;
    }
  }

  /// Opens the home screen of the mode the rider is in.
  static void openHome() {
    if (Get.find<SessionService>().user?.activeMode != UserModel.quick) {
      Get.offAllNamed(AppRoutes.home);
      return;
    }

    // The quick controller is permanent, so it would still hold the orders and profile from
    // the last time (or the last rider on this phone). No quick screen is open at this point,
    // so it can be dropped here; the route creates a new one.
    if (Get.isRegistered<QuickFlowController>()) {
      Get.delete<QuickFlowController>(force: true);
    }
    Get.offAllNamed(AppRoutes.quickHome);
  }
}
