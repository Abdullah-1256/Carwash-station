import 'dart:typed_data';

import 'package:carwash/app/data/models/account_history_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:carwash/app/data/models/saved_address_model.dart';
import 'package:carwash/app/data/models/user_model.dart';
import 'package:carwash/app/data/models/vehicle_model.dart';
import 'package:carwash/app/data/providers/profile_provider.dart';

abstract class IProfileRepository {
  /// Fetches the current profile.
  Future<UserModel> getProfile();

  /// Fetches the current vehicle list.
  Future<List<VehicleModel>> getVehicles();

  /// Saves a new vehicle.
  Future<VehicleModel> addVehicle(VehicleModel vehicle);

  /// Fetches saved addresses for the current profile.
  Future<List<SavedAddressModel>> getSavedAddresses();

  /// Updates editable profile fields for the current user.
  Future<UserModel> updateProfile(UserModel profile);

  /// Creates a new saved address for the current user.
  Future<SavedAddressModel> addSavedAddress(SavedAddressModel address);

  /// Updates an existing saved address for the current user.
  Future<SavedAddressModel> updateSavedAddress(SavedAddressModel address);

  /// Deletes a saved address for the current user.
  Future<void> deleteSavedAddress(String addressId);

  /// Uploads a new profile avatar and returns its public URL.
  Future<String> uploadProfileAvatar({
    required Uint8List bytes,
    required String fileName,
  });

  /// Fetches available payment methods.
  Future<List<PaymentMethodModel>> getPaymentMethods();

  /// Fetches payment slips for the current profile.
  Future<List<PaymentSlipModel>> getPaymentSlips();

  /// Fetches detailed Stripe data for one payment slip.
  Future<PaymentSlipModel> getPaymentSlipDetails(PaymentSlipModel slip);

  /// Fetches account history entries for the current profile.
  Future<List<AccountHistoryModel>> getAccountHistory();
}

class ProfileRepository implements IProfileRepository {
  ProfileRepository(this._provider);

  final ProfileProvider _provider;

  @override
  /// Fetches the current profile.
  Future<UserModel> getProfile() {
    return _provider.fetchProfile();
  }

  @override
  /// Fetches the current vehicle list.
  Future<List<VehicleModel>> getVehicles() {
    return _provider.fetchVehicles();
  }

  @override
  /// Saves a new vehicle.
  Future<VehicleModel> addVehicle(VehicleModel vehicle) {
    return _provider.addVehicle(vehicle);
  }

  @override
  /// Fetches saved addresses for the current profile.
  Future<List<SavedAddressModel>> getSavedAddresses() {
    return _provider.fetchSavedAddresses();
  }

  @override
  /// Updates editable profile fields for the current user.
  Future<UserModel> updateProfile(UserModel profile) {
    return _provider.updateProfile(profile);
  }

  @override
  /// Creates a new saved address for the current user.
  Future<SavedAddressModel> addSavedAddress(SavedAddressModel address) {
    return _provider.addSavedAddress(address);
  }

  @override
  /// Updates an existing saved address for the current user.
  Future<SavedAddressModel> updateSavedAddress(SavedAddressModel address) {
    return _provider.updateSavedAddress(address);
  }

  @override
  /// Deletes a saved address for the current user.
  Future<void> deleteSavedAddress(String addressId) {
    return _provider.deleteSavedAddress(addressId);
  }

  @override
  /// Uploads a new profile avatar and returns its public URL.
  Future<String> uploadProfileAvatar({
    required Uint8List bytes,
    required String fileName,
  }) {
    return _provider.uploadProfileAvatar(bytes: bytes, fileName: fileName);
  }

  @override
  /// Fetches available payment methods.
  Future<List<PaymentMethodModel>> getPaymentMethods() {
    return _provider.fetchPaymentMethods();
  }

  @override
  /// Fetches payment slips for the current profile.
  Future<List<PaymentSlipModel>> getPaymentSlips() {
    return _provider.fetchPaymentSlips();
  }

  @override
  /// Fetches detailed Stripe data for one payment slip.
  Future<PaymentSlipModel> getPaymentSlipDetails(PaymentSlipModel slip) {
    return _provider.fetchPaymentSlipDetails(slip);
  }

  @override
  /// Fetches account history entries for the current profile.
  Future<List<AccountHistoryModel>> getAccountHistory() {
    return _provider.fetchAccountHistory();
  }
}
