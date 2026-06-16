part of 'admin_controller.dart';

extension AdminControllerActions on AdminController {
  /// Prepares the selected booking for the detail page.
  void prepareBookingDetail(String? bookingId) {
    if (bookingId == null || bookingId.trim().isEmpty) {
      return;
    }
    if (selectedBookingId.value == bookingId.trim() &&
        selectedBooking != null) {
      return;
    }
    selectedBookingId.value = bookingId.trim();
    selectedWasherId.value = selectedBooking?.washerId ?? '';
  }

  /// Opens the admin booking detail route.
  void openBookingDetail(AdminBookingModel booking) {
    prepareBookingDetail(booking.id);
    Get.toNamed(AppRoutes.adminBookingDetail, arguments: booking.id);
  }

  /// Shows the selected user's booking history in a sheet.
  void openUserHistory(AdminUserSummaryModel user) {
    Get.bottomSheet<void>(
      AdminUserHistorySheet(user: user, bookings: bookingsForUser(user.id)),
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
    );
  }

  /// Sets the selected washer value before assignment.
  void setSelectedWasherId(String? washerId) {
    selectedWasherId.value = washerId ?? '';
  }

  /// Marks the selected booking as confirmed.
  Future<void> confirmSelectedBooking() => _promptBookingStatusUpdate(
    status: AdminStrings.statusConfirmed,
    title: AdminStrings.confirmStatusTitle,
    message: AdminStrings.confirmStatusMessage,
    loading: isConfirmingBooking,
  );

  /// Marks the selected booking as cancelled.
  Future<void> cancelSelectedBooking() => _promptBookingStatusUpdate(
    status: AdminStrings.statusCancelled,
    title: AdminStrings.cancelStatusTitle,
    message: AdminStrings.cancelStatusMessage,
    loading: isCancellingBooking,
  );

  /// Marks the selected booking as completed.
  Future<void> completeSelectedBooking() => _promptBookingStatusUpdate(
    status: AdminStrings.statusCompleted,
    title: AdminStrings.completeStatusTitle,
    message: AdminStrings.completeStatusMessage,
    loading: isCompletingBooking,
  );

  /// Assigns the currently selected washer to the active booking.
  Future<void> assignSelectedWasher() async {
    final AdminBookingModel? booking = selectedBooking;
    if (booking == null) {
      return;
    }
    if (selectedWasherId.value.trim().isEmpty) {
      AppSnackbar.info(AdminStrings.chooseWasher);
      return;
    }
    try {
      isAssigningWasher.value = true;
      await _adminRepository.assignWasher(
        bookingId: booking.id,
        washerId: selectedWasherId.value,
      );
      await loadAdminData(forceRefresh: true);
      prepareBookingDetail(booking.id);
      AppSnackbar.success(AdminStrings.washerAssigned);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to assign a washer.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
    } finally {
      isAssigningWasher.value = false;
    }
  }

  /// Opens the date picker used by the bookings filter.
  Future<void> pickBookingDate() async {
    final DateTime now = Helpers.pakistanNow();
    final DateTime? selected = await showDatePicker(
      context: Get.context!,
      initialDate: selectedBookingDate.value ?? now,
      firstDate: DateTime(2023),
      lastDate: DateTime(now.year + 2),
    );
    if (selected != null) {
      selectedBookingDate.value = selected;
    }
  }

  /// Opens the start date picker used by the payments filter.
  Future<void> pickPaymentStartDate() async {
    final DateTime now = Helpers.pakistanNow();
    final DateTime? selected = await showDatePicker(
      context: Get.context!,
      initialDate: paymentStartDate.value ?? now,
      firstDate: DateTime(2023),
      lastDate: paymentEndDate.value ?? DateTime(now.year + 2),
    );
    if (selected != null) {
      paymentStartDate.value = selected;
    }
  }

  /// Opens the end date picker used by the payments filter.
  Future<void> pickPaymentEndDate() async {
    final DateTime now = Helpers.pakistanNow();
    final DateTime? selected = await showDatePicker(
      context: Get.context!,
      initialDate: paymentEndDate.value ?? paymentStartDate.value ?? now,
      firstDate: paymentStartDate.value ?? DateTime(2023),
      lastDate: DateTime(now.year + 2),
    );
    if (selected != null) {
      paymentEndDate.value = selected;
    }
  }

  /// Signs the user out and clears session-scoped controllers.
  Future<void> logout() async {
    Get.offAllNamed(AppRoutes.login);
    try {
      await _authRepository.logout();
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Error during logout.',
        error: error,
        stackTrace: stackTrace,
      );
    }
    _deleteSessionControllers();
  }

  Future<void> _updateSelectedBookingStatus(String status, RxBool loading) async {
    final AdminBookingModel? booking = selectedBooking;
    if (booking == null) {
      return;
    }
    try {
      loading.value = true;
      await _adminRepository.updateBookingStatus(
        bookingId: booking.id,
        status: status,
      );
      await loadAdminData(forceRefresh: true);
      prepareBookingDetail(booking.id);
      AppSnackbar.success(AdminStrings.updateSuccess);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to update the booking status.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
    } finally {
      loading.value = false;
    }
  }

  Future<void> _promptBookingStatusUpdate({
    required String status,
    required String title,
    required String message,
    required RxBool loading,
  }) {
    return AppDialog.confirm(
      title: title,
      message: message,
      onConfirm: () {
        _updateSelectedBookingStatus(status, loading);
      },
    );
  }

  void _deleteSessionControllers() {
    if (Get.isRegistered<AppointmentController>()) {
      Get.delete<AppointmentController>(force: true);
    }
    if (Get.isRegistered<BookingLocationController>()) {
      Get.delete<BookingLocationController>(force: true);
    }
    if (Get.isRegistered<BookingController>()) {
      Get.delete<BookingController>(force: true);
    }
    if (Get.isRegistered<ExploreController>()) {
      Get.delete<ExploreController>(force: true);
    }
    if (Get.isRegistered<HomeController>()) {
      Get.delete<HomeController>(force: true);
    }
    if (Get.isRegistered<ProfileController>()) {
      Get.delete<ProfileController>(force: true);
    }
    if (Get.isRegistered<AdminController>()) {
      Get.delete<AdminController>(force: true);
    }
  }
}
