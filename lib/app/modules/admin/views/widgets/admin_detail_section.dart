import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdminDetailSection extends StatelessWidget {
  const AdminDetailSection({
    required this.title,
    required this.items,
    super.key,
    this.footer,
  });

  final String title;
  final List<MapEntry<String, String>> items;
  final Widget? footer;

  /// Builds a titled admin detail card with labeled values.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimensions.spacing16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          SizedBox(height: AppDimensions.spacing12.h),
          ...items.map((MapEntry<String, String> item) {
            return Padding(
              padding: EdgeInsets.only(bottom: AppDimensions.spacing10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 112.w,
                    child: Text(
                      item.key,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.value.isEmpty ? '-' : item.value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          if (footer != null) ...<Widget>[
            SizedBox(height: AppDimensions.spacing8.h),
            footer!,
          ],
        ],
      ),
    );
  }
}
