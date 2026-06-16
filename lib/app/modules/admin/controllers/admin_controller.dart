import 'package:carwash/app/core/constants/admin_strings.dart';
import 'package:carwash/app/core/constants/app_colors.dart';
import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/admin_booking_model.dart';
import 'package:carwash/app/data/models/admin_dashboard_stats_model.dart';
import 'package:carwash/app/data/models/admin_payment_model.dart';
import 'package:carwash/app/data/models/admin_snapshot_model.dart';
import 'package:carwash/app/data/models/admin_user_summary_model.dart';
import 'package:carwash/app/data/models/admin_washer_model.dart';
import 'package:carwash/app/data/repositories/admin_repository.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/modules/admin/views/widgets/admin_user_history_sheet.dart';
import 'package:carwash/app/modules/booking/controllers/appointment_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_location_controller.dart';
import 'package:carwash/app/modules/home/controllers/explore_controller.dart';
import 'package:carwash/app/modules/home/controllers/home_controller.dart';
import 'package:carwash/app/modules/profile/controllers/profile_controller.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_dialog.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

part 'admin_controller_actions.dart';
part 'admin_controller_filters.dart';
part 'admin_controller_navigation.dart';

class AdminController extends GetxController {
  AdminController(this._adminRepository, this._authRepository);

  final IAdminRepository _adminRepository;
  final IAuthRepository _authRepository;
  final AuthService _authService = Get.find<AuthService>();
  final Rxn<AdminDashboardStatsModel> stats = Rxn<AdminDashboardStatsModel>();
  final RxList<AdminBookingModel> bookings = <AdminBookingModel>[].obs;
  final RxList<AdminUserSummaryModel> users = <AdminUserSummaryModel>[].obs;
  final RxList<AdminPaymentModel> payments = <AdminPaymentModel>[].obs;
  final RxList<AdminWasherModel> washers = <AdminWasherModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString bookingSearchQuery = ''.obs;
  final RxString selectedBookingStatus = AdminStrings.allStatuses.obs;
  final RxString selectedPaymentFilter = AdminStrings.paymentFilterAll.obs;
  final RxString selectedBookingSort = AdminStrings.newestFirst.obs;
  final Rxn<DateTime> selectedBookingDate = Rxn<DateTime>();
  final Rxn<DateTime> paymentStartDate = Rxn<DateTime>();
  final Rxn<DateTime> paymentEndDate = Rxn<DateTime>();
  final RxString selectedBookingId = ''.obs;
  final RxString selectedWasherId = ''.obs;
  final RxString actionBookingId = ''.obs;
  final RxBool isAssigningWasher = false.obs;
  final RxBool isConfirmingBooking = false.obs;
  final RxBool isCompletingBooking = false.obs;
  final RxBool isCancellingBooking = false.obs;
  bool _hasLoadedData = false;

  AdminDashboardStatsModel get dashboardStats {
    return stats.value ?? AdminDashboardStatsModel.empty();
  }

  String get adminName {
    final String name = _authService.currentUser.value?.name.trim() ?? '';
    return name.isEmpty ? AdminStrings.adminTab : name;
  }

  bool get isAdmin => _authService.isAdmin;

  AdminBookingModel? get selectedBooking {
    return bookings.firstWhereOrNull((AdminBookingModel item) {
      return item.id == selectedBookingId.value;
    });
  }

  @override
  /// Guards the route and loads admin data during initialization.
  void onInit() {
    super.onInit();
    if (_guardAdminAccess()) {
      loadAdminData();
    }
  }

  /// Loads the admin snapshot and caches it for the panel views.
  Future<void> loadAdminData({bool forceRefresh = false}) async {
    if (!forceRefresh && _hasLoadedData) {
      return;
    }
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final AdminSnapshotModel snapshot = await _adminRepository.getSnapshot();
      stats.value = snapshot.stats;
      bookings.assignAll(snapshot.bookings);
      users.assignAll(snapshot.users);
      payments.assignAll(snapshot.payments);
      washers.assignAll(snapshot.washers);
      if (selectedBookingId.value.isNotEmpty) {
        prepareBookingDetail(selectedBookingId.value);
      }
      _hasLoadedData = true;
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load admin data.',
        error: error,
        stackTrace: stackTrace,
      );
      errorMessage.value = error is StateError
          ? error.message.toString()
          : AdminStrings.loadError;
    } finally {
      isLoading.value = false;
    }
  }

  bool _guardAdminAccess() {
    if (isAdmin) {
      return true;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppSnackbar.error(AdminStrings.accessDenied);
      Get.offAllNamed(
        _authService.isAuthenticated ? AppRoutes.home : AppRoutes.login,
      );
    });
    return false;
  }
}
