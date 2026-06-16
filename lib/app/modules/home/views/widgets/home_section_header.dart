import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeSectionHeader extends StatelessWidget {
  const HomeSectionHeader({
    required this.title,
    required this.action,
    this.onActionTap,
    super.key,
  });

  final String title;
  final String action;
  final VoidCallback? onActionTap;

  /// Builds a section heading with a trailing action label.
  @override
  Widget build(BuildContext context) {
    final Widget actionText = _buildActionText(context);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 340) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: AppDimensions.spacing4.h),
              actionText,
            ],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            SizedBox(width: AppDimensions.spacing12.w),
            actionText,
          ],
        );
      },
    );
  }

  Widget _buildActionText(BuildContext context) {
    final Widget label = Text(
      action,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
    );
    if (onActionTap == null) {
      return label;
    }
    return TextButton(
      onPressed: onActionTap,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.centerLeft,
      ),
      child: label,
    );
  }
}
