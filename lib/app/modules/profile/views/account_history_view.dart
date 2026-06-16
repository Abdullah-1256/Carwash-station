import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/account_history_model.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_info_tile.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_section_scaffold.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AccountHistoryView extends GetView<ProfileController> {
  const AccountHistoryView({super.key});

  /// Builds the account history screen.
  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: AppStrings.accountHistory,
      child: Obx(() {
        if (controller.accountHistory.isEmpty) {
          return const AppEmptyState(
            title: AppStrings.accountHistory,
            subtitle: AppStrings.noAccountHistory,
          );
        }
        return ListView.separated(
          itemCount: controller.accountHistory.length,
          separatorBuilder: (_, __) =>
              SizedBox(height: AppDimensions.spacing12.h),
          itemBuilder: (BuildContext context, int index) {
            final AccountHistoryModel history =
                controller.accountHistory[index];
            return ProfileInfoTile(
              title: history.title,
              subtitle: _historySubtitle(history),
              icon: Icons.verified_user_outlined,
            );
          },
        );
      }),
    );
  }

  String _historySubtitle(AccountHistoryModel history) {
    final String date = Helpers.formatShortDate(history.createdAt);
    if (date.isEmpty) {
      return history.description;
    }
    return '${history.description} - $date';
  }
}
