import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/modules/onboarding/controllers/onboarding_controller.dart';
import 'package:carwash/app/modules/onboarding/views/widgets/onboarding_artwork.dart';
import 'package:carwash/app/modules/onboarding/views/widgets/onboarding_slide_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  /// Builds the paged onboarding flow.
  @override
  Widget build(BuildContext context) {
    final List<String> titles = <String>[
      AppStrings.onboardingTitleOne,
      AppStrings.onboardingTitleTwo,
      AppStrings.onboardingTitleThree,
    ];
    final List<String> bodies = <String>[
      AppStrings.onboardingBodyOne,
      AppStrings.onboardingBodyTwo,
      AppStrings.onboardingBodyThree,
    ];

    return Scaffold(
      body: Obx(
        () => Stack(
          children: <Widget>[
            PageView.builder(
              controller: controller.pageController,
              itemCount: titles.length,
              onPageChanged: controller.onPageChanged,
              itemBuilder: (BuildContext context, int index) {
                final bool dark = index == 2;
                return Container(
                  color: dark ? AppColors.primary : AppColors.backgroundSoft,
                  child: Column(
                    children: <Widget>[
                      Expanded(
                        child: SafeArea(
                          bottom: false,
                          child: OnboardingArtwork(index: index),
                        ),
                      ),
                      OnboardingSlideCard(
                        title: titles[index],
                        body: bodies[index],
                        buttonLabel: index == 2
                            ? AppStrings.getStarted
                            : AppStrings.next,
                        isDark: dark,
                        onTap: controller.next,
                        activeIndex: controller.currentPage.value,
                      ),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              top: AppDimensions.spacing24.h,
              right: AppDimensions.spacing24.w,
              child: TextButton(
                onPressed: controller.skip,
                child: Text(
                  AppStrings.signIn,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: controller.currentPage.value == 2
                        ? AppColors.surface
                        : AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
