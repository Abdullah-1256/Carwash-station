import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_string_lists.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/views/widgets/review_tag_chip.dart';
import 'package:carwash/app/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ReviewView extends GetView<BookingController> {
  const ReviewView({super.key});

  /// Builds the rate and review screen.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimensions.spacing20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  Container(
                    height: 220.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius28.r,
                      ),
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFF49606F), Color(0xFF1C252C)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.local_car_wash_rounded,
                        color: AppColors.surface,
                        size: 72,
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppDimensions.spacing12.h,
                    left: AppDimensions.spacing12.w,
                    child: InkWell(
                      onTap: () => Get.back<void>(),
                      child: Container(
                        width: 38.w,
                        height: 38.w,
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppDimensions.spacing20.h),
              Obx(
                () => Row(
                  children: List<Widget>.generate(
                    5,
                    (int index) => IconButton(
                      onPressed: () => controller.updateRating(index + 1),
                      icon: Icon(
                        index < controller.rating.value
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: AppColors.accent,
                        size: AppDimensions.spacing32.sp,
                      ),
                    ),
                  ),
                ),
              ),
              Wrap(
                spacing: AppDimensions.spacing8.w,
                runSpacing: AppDimensions.spacing8.h,
                children: AppStringLists.reviewTags
                    .map((String tag) => ReviewTagChip(label: tag))
                    .toList(),
              ),
              SizedBox(height: AppDimensions.spacing20.h),
              TextField(
                controller: controller.reviewController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: AppStrings.reviewComment,
                  fillColor: AppColors.surface,
                  filled: true,
                ),
              ),
              SizedBox(height: AppDimensions.spacing20.h),
              Text(
                AppStrings.photoUpload,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: AppDimensions.spacing12.h),
              Row(
                children: List<Widget>.generate(
                  3,
                  (int index) => Container(
                    width: 88.w,
                    height: 88.w,
                    margin: EdgeInsets.only(right: AppDimensions.spacing12.w),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius16.r,
                      ),
                    ),
                    child: const Icon(Icons.add_a_photo_outlined),
                  ),
                ),
              ),
              SizedBox(height: AppDimensions.spacing24.h),
              AppButton(
                label: AppStrings.submitReview,
                onTap: controller.submitReview,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
