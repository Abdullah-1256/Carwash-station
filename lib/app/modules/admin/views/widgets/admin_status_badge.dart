import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:flutter/material.dart';

enum AdminStatusKind { booking, payment, washer }

class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge({required this.label, required this.kind, super.key});

  final String label;
  final AdminStatusKind kind;

  /// Builds a status badge with admin-specific colors and labels.
  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: _displayLabel,
      backgroundColor: _backgroundColor,
      foregroundColor: _foregroundColor,
    );
  }

  Color get _backgroundColor {
    final String value = label.trim().toLowerCase();
    if (_isDanger(value)) {
      return AppColors.danger.withValues(alpha: 0.14);
    }
    if (_isSuccess(value)) {
      return AppColors.success.withValues(alpha: 0.16);
    }
    if (_isInfo(value)) {
      return AppColors.info.withValues(alpha: 0.16);
    }
    return AppColors.accentSoft;
  }

  String get _displayLabel {
    final String value = label.trim();
    if (value.isEmpty) {
      return kind == AdminStatusKind.payment
          ? AdminStrings.paymentUnpaid
          : AdminStrings.statusPending;
    }
    if (kind == AdminStatusKind.payment) {
      return _isSuccess(value.toLowerCase())
          ? AdminStrings.paymentPaid
          : AdminStrings.paymentUnpaid;
    }
    return '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
  }

  Color get _foregroundColor {
    final String value = label.trim().toLowerCase();
    if (_isDanger(value)) {
      return AppColors.danger;
    }
    if (_isSuccess(value)) {
      return AppColors.success;
    }
    if (_isInfo(value)) {
      return AppColors.info;
    }
    return AppColors.coinDark;
  }

  bool _isDanger(String value) {
    return value == 'cancelled' ||
        value == 'failed' ||
        (kind == AdminStatusKind.payment && !_isSuccess(value));
  }

  bool _isInfo(String value) {
    return kind == AdminStatusKind.booking &&
        (value == 'upcoming' || value == 'confirmed');
  }

  bool _isSuccess(String value) {
    return value == 'completed' ||
        value == 'paid' ||
        value == 'available' ||
        value == 'success' ||
        value == 'successful' ||
        value == 'succeeded';
  }
}
