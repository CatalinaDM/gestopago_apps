import 'package:flutter/material.dart';

enum NotificationType { success, error, warning, info }

class AppNotification {
  static void showSuccess(
    BuildContext context, {
    String message = '¡Registro exitoso!',
  }) {
    show(context, message: message, type: NotificationType.success);
  }

  static void showError(
    BuildContext context, {
    required String message,
  }) {
    show(context, message: message, type: NotificationType.error);
  }

  static void showWarning(
    BuildContext context, {
    String message = 'Verifica que los datos ingresados tengan el formato correcto.',
  }) {
    show(context, message: message, type: NotificationType.warning);
  }

  static void showInfo(
    BuildContext context, {
    String message = 'Completa los datos para continuar.',
  }) {
    show(context, message: message, type: NotificationType.info);
  }

  static void show(
    BuildContext context, {
    required String message,
    required NotificationType type,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    Color bgColor;
    Color borderColor;
    Color textColor;
    IconData icon;

    switch (type) {
      case NotificationType.success:
        bgColor = const Color(0xFFE8F8F0);
        borderColor = const Color(0xFF34D399);
        textColor = const Color(0xFF065F46);
        icon = Icons.check_circle_outline;
        break;
      case NotificationType.error:
        bgColor = const Color(0xFFFEE2E2);
        borderColor = const Color(0xFFF87171);
        textColor = const Color(0xFF991B1B);
        icon = Icons.error_outline;
        break;
      case NotificationType.warning:
        bgColor = const Color(0xFFFFFBEB);
        borderColor = const Color(0xFFFBBF24);
        textColor = const Color(0xFF92400E);
        icon = Icons.warning_amber_rounded;
        break;
      case NotificationType.info:
        bgColor = const Color(0xFFEFF8FF);
        borderColor = const Color(0xFF38BDF8);
        textColor = const Color(0xFF1E40AF);
        icon = Icons.info_outline;
        break;
    }

    final isDesktop = MediaQuery.of(context).size.width > 700;

    messenger.showSnackBar(
      SnackBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        behavior: SnackBarBehavior.floating,
        duration: duration,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.symmetric(
          horizontal: isDesktop ? 40 : 16,
          vertical: 16,
        ),
        content: Align(
          alignment: isDesktop ? Alignment.topRight : Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 450 : double.infinity,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: textColor, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      message,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
