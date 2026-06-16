import 'dart:typed_data';

import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/profile_strings.dart';
import 'package:carwash/app/core/services/auth_service.dart';
import 'package:carwash/app/core/services/location_service.dart';
import 'package:carwash/app/core/services/payment_slip_export_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/account_history_model.dart';
import 'package:carwash/app/data/models/address_lookup_model.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:carwash/app/data/models/saved_address_model.dart';
import 'package:carwash/app/data/models/user_model.dart';
import 'package:carwash/app/data/models/vehicle_model.dart';
import 'package:carwash/app/data/repositories/auth_repository.dart';
import 'package:carwash/app/data/repositories/booking_repository.dart';
import 'package:carwash/app/data/repositories/profile_repository.dart';
import 'package:carwash/app/modules/admin/controllers/admin_controller.dart';
import 'package:carwash/app/modules/booking/controllers/appointment_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_controller.dart';
import 'package:carwash/app/modules/booking/controllers/booking_location_controller.dart';
import 'package:carwash/app/modules/home/controllers/explore_controller.dart';
import 'package:carwash/app/modules/home/controllers/home_controller.dart';
import 'package:carwash/app/routes/app_routes.dart';
import 'package:carwash/app/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart' as latlong;

part 'profile_controller_actions.dart';
part 'profile_controller_media.dart';
part 'profile_controller_payment_slip_data.dart';
part 'profile_controller_payment_slips.dart';
part 'profile_controller_profile_form.dart';

class ProfileController extends GetxController {
  ProfileController(
    this._profileRepository,
    this._authRepository,
    this._bookingRepository,
  );

  final IProfileRepository _profileRepository;
  final IAuthRepository _authRepository;
  final IBookingRepository _bookingRepository;
  final AuthService _authService = Get.find<AuthService>();
  final LocationService _locationService = Get.find<LocationService>();
  final ImagePicker _imagePicker = ImagePicker();
  final PaymentSlipExportService _paymentSlipExportService = Get.find();
  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxList<VehicleModel> vehicles = <VehicleModel>[].obs;
  final RxList<SavedAddressModel> savedAddresses = <SavedAddressModel>[].obs;
  final RxList<PaymentMethodModel> paymentMethods = <PaymentMethodModel>[].obs;
  final RxList<PaymentSlipModel> paymentSlips = <PaymentSlipModel>[].obs;
  final RxList<AccountHistoryModel> accountHistory =
      <AccountHistoryModel>[].obs;
  final Rxn<PaymentSlipModel> expandedPaymentSlip = Rxn<PaymentSlipModel>();
  final RxBool isLoading = false.obs, isPaymentSlipExporting = false.obs;
  final RxBool isSavingProfile = false.obs, isSavingAddress = false.obs;
  final RxBool isAddressDefault = false.obs, isAddressGeocoding = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString loadingPaymentSlipId = ''.obs, expandedPaymentSlipId = ''.obs;
  final RxString editingAddressId = ''.obs, deletingAddressId = ''.obs;
  final RxInt upcomingBookings = 0.obs, completedBookings = 0.obs;
  final RxDouble totalSpent = 0.0.obs;
  final Rxn<Uint8List> selectedAvatarBytes = Rxn<Uint8List>();
  final Rxn<latlong.LatLng> addressMapCenter = Rxn<latlong.LatLng>();
  final GlobalKey<FormState> profileFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> addressFormKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController vehicleNameController = TextEditingController();
  final TextEditingController vehiclePlateController = TextEditingController();
  final TextEditingController addressSearchController = TextEditingController();
  final TextEditingController addressLabelController = TextEditingController();
  final TextEditingController addressLineController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final MapController addressMapController = MapController();
  XFile? selectedAvatarFile;

  @override
  /// Loads the profile data on controller initialization.
  void onInit() {
    super.onInit();
    loadProfile();
  }

  /// Loads the profile and vehicle data.
  Future<void> loadProfile({Duration minimumDuration = Duration.zero}) async {
    final DateTime startedAt = DateTime.now();
    try {
      isLoading.value = true;
      errorMessage.value = '';
      final List<dynamic> results =
          await Future.wait<dynamic>(<Future<dynamic>>[
            _profileRepository.getProfile(),
            _profileRepository.getVehicles(),
            _bookingRepository.getBookings(),
            _profileRepository.getSavedAddresses(),
            _profileRepository.getPaymentMethods(),
            _profileRepository.getPaymentSlips(),
            _profileRepository.getAccountHistory(),
          ]);
      final List<BookingModel> bookings = results[2] as List<BookingModel>;
      user.value = results[0] as UserModel;
      _authService.setUser(user.value!);
      vehicles.assignAll(results[1] as List<VehicleModel>);
      _applyBookingMetrics(bookings);
      savedAddresses.assignAll(results[3] as List<SavedAddressModel>);
      paymentMethods.assignAll(results[4] as List<PaymentMethodModel>);
      paymentSlips.assignAll(
        mergePaymentSlips(
          bookings: bookings,
          remoteSlips: results[5] as List<PaymentSlipModel>,
        ),
      );
      accountHistory.assignAll(results[6] as List<AccountHistoryModel>);
      _syncProfileForm();
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load the profile.',
        error: error,
        stackTrace: stackTrace,
      );
      errorMessage.value = AppStrings.genericError;
    } finally {
      final Duration remainingDuration =
          minimumDuration - DateTime.now().difference(startedAt);
      if (remainingDuration > Duration.zero) {
        await Future<void>.delayed(remainingDuration);
      }
      isLoading.value = false;
    }
  }

  void _applyBookingMetrics(List<BookingModel> bookings) {
    upcomingBookings.value = bookings
        .where((BookingModel item) => item.status == AppStrings.upcoming)
        .length;
    final List<BookingModel> completed = bookings
        .where((BookingModel item) => item.status == AppStrings.completed)
        .toList();
    completedBookings.value = completed.length;
    totalSpent.value = completed.fold<double>(
      0,
      (double total, BookingModel item) => total + item.amount,
    );
  }

  @override
  /// Disposes the profile form text controllers.
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    vehicleNameController.dispose();
    vehiclePlateController.dispose();
    addressSearchController.dispose();
    addressLabelController.dispose();
    addressLineController.dispose();
    cityController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    addressMapController.dispose();
    super.onClose();
  }
}
