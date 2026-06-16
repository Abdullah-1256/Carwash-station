import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/profile_strings.dart';
import 'package:carwash/app/data/models/saved_address_model.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_info_tile.dart';
import 'package:carwash/app/modules/profile/views/widgets/profile_section_scaffold.dart';
import 'package:carwash/app/modules/profile/views/widgets/saved_address_form_sheet.dart';
import 'package:carwash/app/widgets/app_badge.dart';
import 'package:carwash/app/widgets/app_dialog.dart';
import 'package:carwash/app/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class SavedAddressesView extends GetView<ProfileController> {
  const SavedAddressesView({super.key});

  /// Builds the saved addresses screen.
  @override
  Widget build(BuildContext context) {
    return ProfileSectionScaffold(
      title: AppStrings.savedAddresses,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _openAddressSheet();
        },
        child: const Icon(Icons.add_rounded),
      ),
      child: Obx(() {
        if (controller.savedAddresses.isEmpty) {
          return AppEmptyState(
            title: AppStrings.savedAddresses,
            subtitle: AppStrings.noSavedAddresses,
            buttonLabel: ProfileStrings.addFirstAddress,
            onTap: () async {
              await _openAddressSheet();
            },
          );
        }
        return ListView.separated(
          itemCount: controller.savedAddresses.length,
          separatorBuilder: (_, __) =>
              SizedBox(height: AppDimensions.spacing12.h),
          itemBuilder: (BuildContext context, int index) {
            final SavedAddressModel address = controller.savedAddresses[index];
            return ProfileInfoTile(
              title: address.label,
              subtitle: _addressSubtitle(address),
              icon: Icons.location_on_outlined,
              trailing: _buildTrailing(context, address),
            );
          },
        );
      }),
    );
  }

  Widget _buildTrailing(BuildContext context, SavedAddressModel address) {
    final bool isDeleting = controller.deletingAddressId.value == address.id;
    if (isDeleting) {
      return SizedBox(
        width: AppDimensions.spacing20.w,
        height: AppDimensions.spacing20.w,
        child: const CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (address.isDefault) ...<Widget>[
          const AppBadge(label: AppStrings.defaultAddress),
          SizedBox(width: AppDimensions.spacing8.w),
        ],
        PopupMenuButton<String>(
          onSelected: (String value) {
            if (value == ProfileStrings.edit) {
              _openAddressSheet(address: address);
              return;
            }
            AppDialog.confirm(
              title: ProfileStrings.deleteAddress,
              message: ProfileStrings.deleteAddressMessage,
              onConfirm: () {
                controller.deleteAddress(address);
              },
            );
          },
          itemBuilder: (_) {
            return const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: ProfileStrings.edit,
                child: Text(ProfileStrings.edit),
              ),
              PopupMenuItem<String>(
                value: ProfileStrings.delete,
                child: Text(ProfileStrings.delete),
              ),
            ];
          },
        ),
      ],
    );
  }

  Future<void> _openAddressSheet({SavedAddressModel? address}) async {
    await controller.initializeAddressPicker(address: address);
    final String title = controller.isEditingAddress
        ? ProfileStrings.editAddress
        : ProfileStrings.addAddress;
    Get.bottomSheet<void>(
      SavedAddressFormSheet(controller: controller, title: title),
      isScrollControlled: true,
    );
  }

  String _addressSubtitle(SavedAddressModel address) {
    final List<String> parts = <String>[
      address.addressLine,
      address.city,
      address.state,
      address.postalCode,
    ].where((String value) => value.trim().isNotEmpty).toList();
    return parts.join(', ');
  }
}
