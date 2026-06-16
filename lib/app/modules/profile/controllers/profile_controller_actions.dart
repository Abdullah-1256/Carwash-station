part of 'profile_controller.dart';

extension ProfileControllerActions on ProfileController {
  /// Navigates to the profile edit screen.
  void openEditProfile() {
    prepareProfileForm();
    Get.toNamed(AppRoutes.editProfile);
  }

  /// Navigates to the vehicle management screen.
  void openVehicles() => Get.toNamed(AppRoutes.vehicles);

  /// Navigates to saved addresses.
  void openSavedAddresses() => Get.toNamed(AppRoutes.savedAddresses);

  /// Navigates to payment methods.
  void openPaymentMethods() => Get.toNamed(AppRoutes.paymentMethods);

  /// Navigates to payment slips.
  void openPaymentSlips() => Get.toNamed(AppRoutes.paymentSlips);

  /// Navigates to account history.
  void openAccountHistory() => Get.toNamed(AppRoutes.accountHistory);

  /// Adds a new vehicle to the local list and repository.
  Future<void> addVehicle() async {
    if (vehicleNameController.text.trim().isEmpty ||
        vehiclePlateController.text.trim().isEmpty) {
      AppSnackbar.error(AppStrings.requiredField);
      return;
    }

    final VehicleModel vehicle = VehicleModel(
      id: '',
      name: vehicleNameController.text.trim(),
      plate: vehiclePlateController.text.trim(),
      color: 'Teal',
      iconKey: 'sedan',
      isPrimary: vehicles.isEmpty,
    );

    final VehicleModel savedVehicle = await _profileRepository.addVehicle(
      vehicle,
    );
    vehicles.add(savedVehicle);
    vehicleNameController.clear();
    vehiclePlateController.clear();
    AppSnackbar.success(AppStrings.vehicleAdded);
  }

  /// Signs the user out and returns to the login screen.
  Future<void> logout() async {
    await _authRepository.logout();
    _deleteSessionControllers();
    Get.offAllNamed(AppRoutes.login);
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
    if (Get.isRegistered<AdminController>()) {
      Get.delete<AdminController>(force: true);
    }
  }
}
