import 'package:carwash/app/modules/admin/bindings/admin_binding.dart';
import 'package:carwash/app/modules/admin/views/admin_booking_detail_view.dart';
import 'package:carwash/app/modules/admin/views/admin_bookings_view.dart';
import 'package:carwash/app/modules/admin/views/admin_dashboard_view.dart';
import 'package:carwash/app/modules/admin/views/admin_payments_view.dart';
import 'package:carwash/app/modules/admin/views/admin_users_view.dart';
import 'package:carwash/app/modules/auth/bindings/auth_binding.dart';
import 'package:carwash/app/modules/auth/bindings/otp_binding.dart';
import 'package:carwash/app/modules/auth/views/login_view.dart';
import 'package:carwash/app/modules/auth/views/otp_email_view.dart';
import 'package:carwash/app/modules/auth/views/otp_verify_view.dart';
import 'package:carwash/app/modules/auth/views/otp_verification_view.dart';
import 'package:carwash/app/modules/auth/views/register_view.dart';
import 'package:carwash/app/modules/booking/bindings/booking_binding.dart';
import 'package:carwash/app/modules/booking/views/bookings_view.dart';
import 'package:carwash/app/modules/booking/views/confirmed_view.dart';
import 'package:carwash/app/modules/booking/views/payment_view.dart';
import 'package:carwash/app/modules/booking/views/pick_location_view.dart';
import 'package:carwash/app/modules/booking/views/review_view.dart';
import 'package:carwash/app/modules/booking/views/schedule_view.dart';
import 'package:carwash/app/modules/booking/views/select_service_view.dart';
import 'package:carwash/app/modules/booking/views/tracking_view.dart';
import 'package:carwash/app/modules/home/bindings/home_binding.dart';
import 'package:carwash/app/modules/home/views/explore_view.dart';
import 'package:carwash/app/modules/home/views/home_view.dart';
import 'package:carwash/app/modules/home/views/rewards_view.dart';
import 'package:carwash/app/modules/onboarding/bindings/onboarding_binding.dart';
import 'package:carwash/app/modules/onboarding/views/onboarding_view.dart';
import 'package:carwash/app/modules/profile/bindings/profile_binding.dart';
import 'package:carwash/app/modules/profile/views/account_history_view.dart';
import 'package:carwash/app/modules/profile/views/edit_profile_view.dart';
import 'package:carwash/app/modules/profile/views/payment_methods_view.dart';
import 'package:carwash/app/modules/profile/views/payment_slips_view.dart';
import 'package:carwash/app/modules/profile/views/profile_view.dart';
import 'package:carwash/app/modules/profile/views/saved_addresses_view.dart';
import 'package:carwash/app/modules/profile/views/vehicles_view.dart';
import 'package:carwash/app/modules/splash/bindings/splash_binding.dart';
import 'package:carwash/app/modules/splash/views/splash_view.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:get/get.dart';

abstract class AppPages {
  static final List<GetPage<dynamic>> pages = <GetPage<dynamic>>[
    GetPage<dynamic>(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: AuthBinding(tag: AppRoutes.login),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.otpEmail,
      page: () => const OtpEmailView(),
      binding: OtpBinding(tag: AppRoutes.otpEmail),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.otpVerify,
      page: () => const OtpVerifyView(),
      binding: OtpBinding(tag: AppRoutes.otpEmail),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.otpVerification,
      page: () => const OtpVerificationView(),
      binding: AuthBinding(tag: AppRoutes.otpVerification),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: AuthBinding(tag: AppRoutes.register),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardView(),
      binding: AdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.adminBookings,
      page: () => const AdminBookingsView(),
      binding: AdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.adminBookingDetail,
      page: () => const AdminBookingDetailView(),
      binding: AdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.adminUsers,
      page: () => const AdminUsersView(),
      binding: AdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.adminPayments,
      page: () => const AdminPaymentsView(),
      binding: AdminBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.explore,
      page: () => const ExploreView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.rewards,
      page: () => const RewardsView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.selectService,
      page: () => const SelectServiceView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.pickLocation,
      page: () => const PickLocationView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.schedule,
      page: () => const ScheduleView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.payment,
      page: () => const PaymentView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.confirmed,
      page: () => const ConfirmedView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.tracking,
      page: () => const TrackingView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.bookings,
      page: () => const BookingsView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.review,
      page: () => const ReviewView(),
      binding: BookingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.editProfile,
      page: () => const EditProfileView(),
      binding: ProfileBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.vehicles,
      page: () => const VehiclesView(),
      binding: ProfileBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.savedAddresses,
      page: () => const SavedAddressesView(),
      binding: ProfileBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.paymentMethods,
      page: () => const PaymentMethodsView(),
      binding: ProfileBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.paymentSlips,
      page: () => const PaymentSlipsView(),
      binding: ProfileBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage<dynamic>(
      name: AppRoutes.accountHistory,
      page: () => const AccountHistoryView(),
      binding: ProfileBinding(),
      transition: Transition.fadeIn,
    ),
  ];
}
