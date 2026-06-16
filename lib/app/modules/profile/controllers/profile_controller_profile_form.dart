part of 'profile_controller.dart';

extension ProfileControllerProfileForm on ProfileController {
  /// Returns true when the address form is editing an existing address.
  bool get isEditingAddress => editingAddressId.value.isNotEmpty;

  /// Preloads current user data into the editable profile fields.
  void prepareProfileForm() {
    _syncProfileForm();
    selectedAvatarFile = null;
    selectedAvatarBytes.value = null;
  }

  /// Prepares the address form for a new saved address.
  void prepareNewAddress() {
    editingAddressId.value = '';
    addressSearchController.clear();
    addressLabelController.clear();
    addressLineController.clear();
    cityController.clear();
    stateController.clear();
    postalCodeController.clear();
    isAddressDefault.value = savedAddresses.isEmpty;
    addressMapCenter.value = null;
  }

  /// Prepares the address form for editing a saved address.
  void prepareAddressForm(SavedAddressModel address) {
    editingAddressId.value = address.id;
    addressSearchController.text = <String>[
      address.addressLine,
      address.city,
      address.state,
      address.postalCode,
    ].where((String value) => value.trim().isNotEmpty).join(', ');
    addressLabelController.text = address.label;
    addressLineController.text = address.addressLine;
    cityController.text = address.city;
    stateController.text = address.state;
    postalCodeController.text = address.postalCode;
    isAddressDefault.value = address.isDefault;
    if (address.latitude != null && address.longitude != null) {
      addressMapCenter.value = latlong.LatLng(
        address.latitude!,
        address.longitude!,
      );
    }
  }

  /// Saves the edited profile fields and refreshes the in-memory session.
  Future<bool> saveProfile() async {
    final UserModel? currentUser = user.value;
    final FormState? state = profileFormKey.currentState;
    if (currentUser == null || state == null || !state.validate()) {
      return false;
    }

    try {
      isSavingProfile.value = true;
      String avatarUrl = currentUser.avatarUrl;
      if (selectedAvatarFile != null && selectedAvatarBytes.value != null) {
        avatarUrl = await _profileRepository.uploadProfileAvatar(
          bytes: selectedAvatarBytes.value!,
          fileName: selectedAvatarFile!.name,
        );
      }
      final UserModel draft = currentUser.copyWith(
        name: nameController.text.trim(),
        phone: phoneController.text.trim(),
        avatarUrl: avatarUrl,
      );
      final UserModel updatedUser = await _profileRepository.updateProfile(
        draft,
      );
      user.value = updatedUser;
      _authService.setUser(updatedUser);
      await refreshProfileSection(
        successMessage: ProfileStrings.profileUpdated,
      );
      return true;
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to save the profile.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
      return false;
    } finally {
      isSavingProfile.value = false;
    }
  }

  /// Saves a new or edited saved address and returns the success message.
  Future<String?> saveAddress() async {
    final FormState? state = addressFormKey.currentState;
    if (state == null || !state.validate()) {
      return null;
    }
    if (addressMapCenter.value == null) {
      AppSnackbar.error(ProfileStrings.selectLocationOnMap);
      return null;
    }

    final bool wasEditing = isEditingAddress;
    final SavedAddressModel draft = SavedAddressModel(
      id: editingAddressId.value,
      userId: user.value?.id ?? '',
      label: addressLabelController.text.trim(),
      addressLine: addressLineController.text.trim(),
      city: cityController.text.trim(),
      state: stateController.text.trim(),
      postalCode: postalCodeController.text.trim(),
      isDefault: isAddressDefault.value,
      latitude: addressMapCenter.value?.latitude,
      longitude: addressMapCenter.value?.longitude,
    );

    try {
      isSavingAddress.value = true;
      if (wasEditing) {
        await _profileRepository.updateSavedAddress(draft);
      } else {
        await _profileRepository.addSavedAddress(draft);
      }
      prepareNewAddress();
      return wasEditing
          ? ProfileStrings.addressUpdated
          : ProfileStrings.addressAdded;
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to save the address.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
      return null;
    } finally {
      isSavingAddress.value = false;
    }
  }

  /// Deletes a saved address, then reloads the address list.
  Future<void> deleteAddress(SavedAddressModel address) async {
    try {
      deletingAddressId.value = address.id;
      await _profileRepository.deleteSavedAddress(address.id);
      await refreshProfileSection(
        successMessage: ProfileStrings.addressDeleted,
      );
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to delete the address.',
        error: error,
        stackTrace: stackTrace,
      );
      AppSnackbar.error(AppStrings.genericError);
    } finally {
      deletingAddressId.value = '';
    }
  }

  /// Refreshes the profile section and optionally shows a success message.
  Future<void> refreshProfileSection({String? successMessage}) async {
    await loadProfile(minimumDuration: const Duration(seconds: 1));
    if (successMessage != null && successMessage.trim().isNotEmpty) {
      AppSnackbar.success(successMessage);
    }
  }

  void _syncProfileForm() {
    final UserModel? currentUser = user.value;
    if (currentUser == null) {
      return;
    }
    nameController.text = currentUser.name;
    phoneController.text = currentUser.phone;
  }
}
