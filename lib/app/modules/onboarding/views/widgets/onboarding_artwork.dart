import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OnboardingArtwork extends StatelessWidget {
  const OnboardingArtwork({required this.index, super.key});

  final int index;

  /// Builds the illustration section for a given onboarding page.
  @override
  Widget build(BuildContext context) {
    switch (index) {
      case 0:
        return const _DoorstepArtwork();
      case 1:
        return const _PackageArtwork();
      default:
        return const _RewardsArtwork();
    }
  }
}

class _DoorstepArtwork extends StatelessWidget {
  const _DoorstepArtwork();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[Color(0xFFDFF6F8), Color(0xFFEEF4F6)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        Positioned(
          left: 24.w,
          right: 24.w,
          bottom: 40.h,
          child: Container(
            height: 120.h,
            decoration: BoxDecoration(
              color: const Color(0xFF0F6E56),
              borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
            ),
            child: Stack(
              children: <Widget>[
                Positioned(
                  left: 24.w,
                  right: 24.w,
                  bottom: 24.h,
                  child: Container(
                    height: 52.h,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radius16.r,
                      ),
                    ),
                  ),
                ),
                Positioned(top: 20.h, left: 34.w, child: const _Wheel()),
                Positioned(top: 20.h, right: 34.w, child: const _Wheel()),
              ],
            ),
          ),
        ),
        Positioned(
          right: 40.w,
          bottom: 110.h,
          child: Container(
            width: 68.w,
            height: 120.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF3A52D),
              borderRadius: BorderRadius.circular(AppDimensions.radius8.r),
              border: Border.all(color: AppColors.primaryDark, width: 3.w),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                Container(width: 3.w, color: AppColors.primaryDark),
                Container(width: 3.w, color: AppColors.primaryDark),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PackageArtwork extends StatelessWidget {
  const _PackageArtwork();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.brandGradient,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(top: 52.h, left: 40.w, child: const _Sparkle()),
          Positioned(
            top: 88.h,
            right: 54.w,
            child: const _Sparkle(size: AppDimensions.spacing20),
          ),
          Positioned(
            left: 72.w,
            right: 72.w,
            bottom: 72.h,
            child: Container(
              height: 120.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: <Color>[AppColors.coin, AppColors.coinDark],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF8C5A17), width: 3.w),
              ),
              alignment: Alignment.center,
              child: Text(
                '₹',
                style: Theme.of(
                  context,
                ).textTheme.headlineLarge?.copyWith(color: AppColors.coinDark),
              ),
            ),
          ),
          Positioned(
            left: 116.w,
            bottom: 32.h,
            child: const _Coin(size: AppDimensions.spacing80),
          ),
          Positioned(
            right: 92.w,
            bottom: 20.h,
            child: const _Coin(size: AppDimensions.spacing72),
          ),
        ],
      ),
    );
  }
}

class _RewardsArtwork extends StatelessWidget {
  const _RewardsArtwork();

  @override
  Widget build(BuildContext context) {
    return const _PackageArtwork();
  }
}

class _Sparkle extends StatelessWidget {
  const _Sparkle({this.size = AppDimensions.spacing24});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_awesome_rounded,
      color: AppColors.surface,
      size: size.sp,
    );
  }
}

class _Coin extends StatelessWidget {
  const _Coin({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.coin, AppColors.coinDark],
        ),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF8C5A17), width: 2.w),
      ),
      alignment: Alignment.center,
      child: Text(
        '₹',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: AppColors.coinDark,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Wheel extends StatelessWidget {
  const _Wheel();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22.w,
      height: 22.w,
      decoration: const BoxDecoration(
        color: AppColors.textPrimary,
        shape: BoxShape.circle,
      ),
    );
  }
}
