part of 'profile_controller.dart';

extension ProfileControllerMedia on ProfileController {
  /// Opens the gallery and prepares a new profile photo for upload.
  Future<void> pickProfileImage() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (file == null) {
        return;
      }
      selectedAvatarFile = file;
      selectedAvatarBytes.value = await file.readAsBytes();
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to pick a profile image.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
    }
  }

  /// Prepares the address form and map state for add or edit.
  Future<void> initializeAddressPicker({SavedAddressModel? address}) async {
    if (address == null) {
      prepareNewAddress();
      return;
    }
    prepareAddressForm(address);
    final double? latitude = address.latitude;
    final double? longitude = address.longitude;
    if (latitude == null || longitude == null) {
      return;
    }
    addressSearchController.text = _addressSearchLabel(address);
    _moveAddressMap(latitude, longitude);
  }

  /// Searches an address, then fills the form and map position.
  Future<void> searchAddressLocation(String query) async {
    final String trimmedQuery = query.trim();
    if (trimmedQuery.isEmpty) {
      return;
    }
    isAddressGeocoding.value = true;
    final AddressLookupModel? result = await _locationService
        .searchAddressLookup(trimmedQuery);
    isAddressGeocoding.value = false;
    if (result == null) {
      AppSnackbar.error(AppStrings.locationUnavailable);
      return;
    }
    _applyAddressLookup(result);
  }

  /// Reverse geocodes a tapped map point and fills the form.
  Future<void> selectAddressMapPoint(latlong.LatLng point) async {
    isAddressGeocoding.value = true;
    final AddressLookupModel? result = await _locationService
        .reverseGeocodeLookup(
          latitude: point.latitude,
          longitude: point.longitude,
        );
    isAddressGeocoding.value = false;
    if (result == null) {
      AppSnackbar.error(AppStrings.locationUnavailable);
      return;
    }
    _applyAddressLookup(result);
  }

  void _applyAddressLookup(AddressLookupModel result) {
    addressSearchController.text = result.fullAddress;
    addressLineController.text = result.addressLine;
    cityController.text = result.city;
    stateController.text = result.state;
    postalCodeController.text = result.postalCode;
    if (addressLabelController.text.trim().isEmpty) {
      addressLabelController.text = result.label;
    }
    _moveAddressMap(result.latitude, result.longitude);
  }

  void _moveAddressMap(double latitude, double longitude) {
    final latlong.LatLng center = latlong.LatLng(latitude, longitude);
    addressMapCenter.value = center;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      addressMapController.move(center, 16);
    });
  }

  String _addressSearchLabel(SavedAddressModel address) {
    return <String>[
      address.addressLine,
      address.city,
      address.state,
      address.postalCode,
    ].where((String value) => value.trim().isNotEmpty).join(', ');
  }
}
