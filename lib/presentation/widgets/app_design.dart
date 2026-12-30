import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_routes.dart';
import '../../core/services/delivery_mode_service.dart';
import '../../core/services/online_status_service.dart';
import '../../core/services/push_notification_service.dart';
import '../../core/services/session_service.dart';
import '../../data/models/user_model.dart';

/// Blue header with the skyline background used by every main screen.
class AppHeaderBox extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const AppHeaderBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 24),
    this.radius = 32,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: padding.add(EdgeInsets.only(top: top)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.deepBlue, Color(0xFF1976D2), Color(0xFF42A5F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        image: const DecorationImage(
          image: AssetImage('assets/images/bg_header.png'),
          fit: BoxFit.cover,
          alignment: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
      ),
      child: child,
    );
  }
}

/// "Total / Success / Failed" tile that sits inside the header (number + label, tinted by [color]).
class StatCard extends StatelessWidget {
  final Color color;
  final String value;
  final String label;

  const StatCard({
    super.key,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // Scales down as one piece, so big counts and large phone fonts never overflow.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                height: 1,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              label.replaceFirst(' ', '\n'),
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.15,
                fontWeight: FontWeight.w600,
                color: AppTheme.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String twoDigits(int value) => value.toString().padLeft(2, '0');

/// Rounded white card used for sections of the summary / profile screens.
class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Donut chart: success (green), failed (red) and the remainder (grey).
class DonutChart extends StatelessWidget {
  final double success;
  final double failed;
  final double size;
  final Widget? center;

  const DonutChart({
    super.key,
    required this.success,
    required this.failed,
    this.size = 130,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutPainter(success: success, failed: failed),
        child: Center(child: center),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double success;
  final double failed;

  _DonutPainter({required this.success, required this.failed});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke,
        size.height - stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFD9DFEA);
    canvas.drawArc(rect, 0, math.pi * 2, false, paint);

    final total = success + failed;
    if (total <= 0) return;

    var start = -math.pi / 2;
    final successSweep = math.pi * 2 * (success / total);
    final failedSweep = math.pi * 2 * (failed / total);

    if (success > 0) {
      paint.color = AppTheme.success;
      canvas.drawArc(rect, start, successSweep, false, paint);
      start += successSweep;
    }
    if (failed > 0) {
      paint.color = AppTheme.danger;
      canvas.drawArc(rect, start, failedSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.success != success || old.failed != failed;
}

/// The confirmation popup of the whole app (mode, online status, logout, exit).
/// True only when the rider pressed [yesText]; closing it any other way is a no.
Future<bool> showConfirmSwal({
  required IconData icon,
  required String title,
  required String message,
  required String yesText,
  String noText = 'Cancel',
  Color color = AppTheme.danger,
}) async {
  final confirmed = await Get.dialog<bool>(
    _ConfirmSwal(
      icon: icon,
      title: title,
      message: message,
      yesText: yesText,
      noText: noText,
      color: color,
    ),
  );
  return confirmed ?? false;
}

class _ConfirmSwal extends StatelessWidget {
  const _ConfirmSwal({
    required this.icon,
    required this.title,
    required this.message,
    required this.yesText,
    required this.noText,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String message;
  final String yesText;
  final String noText;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Navigator, not Get.back(): that one closes an open snackbar instead of the popup.
    void close(bool answer) => Navigator.of(context).pop(answer);
    final shape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.8, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.35), width: 3),
                ),
                child: Icon(icon, color: color, size: 34),
              ),
              const SizedBox(height: 16),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.ink)),
              const SizedBox(height: 8),
              Text(message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14, height: 1.4, color: AppTheme.muted)),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => close(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.muted,
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: shape,
                      ),
                      child: Text(noText,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => close(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: shape,
                      ),
                      child: Text(yesText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Empty list state (open box illustration + refresh button).
class EmptyOrdersView extends StatelessWidget {
  final VoidCallback onRefresh;

  const EmptyOrdersView({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 30),
        Center(
          child: Image.asset('assets/images/empty_orders.png', width: 230),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text('No Orders Yet',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.ink)),
        ),
        const SizedBox(height: 8),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 40),
          child: Text(
            "You don't have any shipments assigned today. Please check again later.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppTheme.muted, height: 1.4),
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: OutlinedButton.icon(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Refresh',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.brandBlue,
              side: const BorderSide(color: AppTheme.brandBlue, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 13),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(26)),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bell icon of the headers: opens the notification inbox, with an unread badge.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final count = PushNotificationService.instance.unreadCount.value;
      return IconButton(
        tooltip: 'Notifications',
        onPressed: () => Get.toNamed(AppRoutes.notifications),
        icon: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.notifications_none_rounded,
                color: Colors.white, size: 26),
            if (count > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  constraints:
                      const BoxConstraints(minWidth: 16, minHeight: 16),
                  decoration: const BoxDecoration(
                    color: AppTheme.danger,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Text(
                    count > 99 ? '99+' : '$count',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

/// Compact Online / Offline switch for the headers, shown next to the notification bell.
class OnlineSwitch extends StatefulWidget {
  const OnlineSwitch({super.key});

  @override
  State<OnlineSwitch> createState() => _OnlineSwitchState();
}

class _OnlineSwitchState extends State<OnlineSwitch> {
  late final OnlineStatusService _service = OnlineStatusService.instance;

  @override
  void initState() {
    super.initState();
    _service.refresh();
  }

  /// Asks first; the status is only sent to the server after the rider confirms.
  /// The switch itself never moves until the server accepted the change.
  Future<void> _confirmAndSet(bool value) async {
    final ok = await showConfirmSwal(
      icon: value ? Icons.wifi_rounded : Icons.wifi_off_rounded,
      title: value ? 'Go Online?' : 'Go Offline?',
      message: value
          ? 'You will start receiving new orders.'
          : 'You will stop receiving new orders.',
      yesText: value ? 'Go Online' : 'Go Offline',
      color: value ? AppTheme.success : AppTheme.danger,
    );
    if (ok) {
      await _service.setOnline(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final online = _service.isOnline.value;
      final busy = _service.isBusy.value;
      return Container(
        padding: const EdgeInsets.only(left: 10, right: 2),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white38),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: online ? const Color(0xFF4ADE80) : Colors.white54,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              online ? 'Online' : 'Offline',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 2),
            SizedBox(
              width: 46,
              height: 30,
              child: Transform.scale(
                scale: 0.75,
                child: Switch(
                  value: online,
                  onChanged: busy ? null : _confirmAndSet,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  activeColor: Colors.white,
                  activeTrackColor: const Color(0xFF22C55E),
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: Colors.white30,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Quick | Standard switch of the headers. Only shown to a rider set up for both.
class DeliveryModeSwitch extends StatelessWidget {
  const DeliveryModeSwitch({super.key});

  Future<void> _confirmAndSwitch(String mode, int pending) async {
    final toQuick = mode == UserModel.quick;
    final ok = await showConfirmSwal(
      icon: toQuick ? Icons.bolt_rounded : Icons.local_shipping_outlined,
      title: toQuick ? 'Switch to Quick?' : 'Switch to Standard?',
      message: toQuick
          ? 'You will see your 30-minute orders, and new ones can be assigned to you.'
          : 'New quick orders will not be auto-assigned to you in Standard mode. '
              '${pending > 0 ? 'Your pending quick orders stay with you.' : ''}'
              .trim(),
      yesText: 'Yes, Switch',
      color: AppTheme.brandBlue,
    );
    if (ok) await DeliveryModeService.instance.switchTo(mode);
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionService>();
    final service = DeliveryModeService.instance;

    return Obx(() {
      final user = session.user;
      final busy = service.isBusy.value;
      final pending = session.pendingQuickOrders.value;
      if (user == null || !user.canSwitchMode) return const SizedBox.shrink();

      return Container(
        margin: const EdgeInsets.only(top: 4, bottom: 14),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: Colors.white38),
        ),
        child: Row(
          children: [
            _ModeSegment(
              icon: Icons.bolt_rounded,
              label: 'Quick',
              selected: user.isQuickFlow,
              busy: busy,
              // The count matters in Standard, where the quick list is not on screen.
              badge: user.isQuickFlow ? 0 : pending,
              onTap: () => _confirmAndSwitch(UserModel.quick, pending),
            ),
            _ModeSegment(
              icon: Icons.local_shipping_outlined,
              label: 'Standard',
              selected: !user.isQuickFlow,
              busy: busy,
              onTap: () => _confirmAndSwitch(UserModel.standard, pending),
            ),
          ],
        ),
      );
    });
  }
}

class _ModeSegment extends StatelessWidget {
  const _ModeSegment({
    required this.icon,
    required this.label,
    required this.selected,
    required this.busy,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool busy;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.deepBlue : Colors.white;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: busy || selected ? null : onTap,
          child: Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy && !selected)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                else
                  Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ),
                if (badge > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppTheme.danger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(badge > 99 ? '99+' : '$badge',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
