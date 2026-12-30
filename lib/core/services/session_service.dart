import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:delivery_boy/data/models/user_model.dart';
import 'package:delivery_boy/core/constants/app_constants.dart';

class SessionService extends GetxService {
  final _storage = GetStorage();
  final _token = RxnString();
  final _user = Rxn<UserModel>();

  String? get token => _token.value;
  UserModel? get user => _user.value;

  bool get isLoggedIn => _token.value != null;
  /// Demo login (see AuthController) uses a placeholder token the server never issued.
  bool get isMockSession => _token.value?.startsWith('mock_') ?? false;
  bool get isQuickFlow => _user.value?.isQuickFlow ?? false;

  /// Quick orders waiting for the rider, shown on the mode switch while he is in Standard.
  final pendingQuickOrders = 0.obs;

  /// Goes up with every mode change, so an older profile answer cannot undo a newer switch.
  int modeChanges = 0;

  @override
  void onInit() {
    super.onInit();
    _loadSession();
  }

  void _loadSession() {
    final token = _storage.read<String>(AppConstants.tokenKey);
    final userJson = _storage.read<String>('user_data');

    if (token != null) {
      _token.value = token;
    }
    if (userJson != null) {
      try {
        _user.value = UserModel.fromJson(jsonDecode(userJson));
      } catch (e) {
        debugPrint('Error decoding user session: $e');
      }
    }
  }

  void saveSession(UserModel userModel) {
    _user.value = userModel;
    _token.value = userModel.token;

    _storage.write(AppConstants.tokenKey, userModel.token);
    _storage.write('user_data', jsonEncode(userModel.toJson()));
  }

  /// Takes over the mode fields of a server answer without touching the login itself.
  void applyModes(Map data) {
    final current = _user.value;
    if (current == null) return;
    final updated = current.withModes(data);
    _user.value = updated;
    pendingQuickOrders.value =
        int.tryParse('${data['pending_quick_orders'] ?? 0}') ?? 0;
    _storage.write('user_data', jsonEncode(updated.toJson()));
  }

  void clearSession() {
    pendingQuickOrders.value = 0;
    _token.value = null;
    _user.value = null;
    _storage.remove(AppConstants.tokenKey);
    _storage.remove('user_data');
  }
}
