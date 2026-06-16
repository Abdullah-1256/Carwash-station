import 'dart:typed_data';

import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/constants/supabase_endpoints.dart';
import 'package:carwash/app/core/services/api_service.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/account_history_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/payment_slip_model.dart';
import 'package:carwash/app/data/models/saved_address_model.dart';
import 'package:carwash/app/data/models/user_model.dart';
import 'package:carwash/app/data/models/vehicle_model.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'profile_payment_provider.dart';
part 'profile_mutation_provider.dart';
part 'profile_provider_helpers.dart';

class ProfileProvider {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  SupabaseClient get _client => _supabaseService.client!;
  User? get _currentUser => _supabaseService.client?.auth.currentUser;

  /// Fetches the profile data for the current user.
  Future<UserModel> fetchProfile() async {
    try {
      final User? user = _currentUser;
      if (user == null) {
        throw StateError('A signed-in user is required to load a profile.');
      }
      final Map<String, dynamic> row = await _client
          .from(SupabaseEndpoints.profiles)
          .select()
          .eq('id', user.id)
          .single();
      Helpers.logApiResponse(source: 'profiles.select.single', data: row);
      return UserModel.fromJson(row);
    } catch (error, stackTrace) {
      final User? user = _currentUser;
      if (user != null) {
        return UserModel.fromSupabase(user);
      }
      Helpers.logger.e(
        'Unable to load the profile.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Fetches the saved vehicles for the current profile.
  Future<List<VehicleModel>> fetchVehicles() async {
    try {
      if (!_supabaseService.isConfigured || _supabaseService.client == null) {
        return <VehicleModel>[];
      }
      final User? user = _currentUser;
      if (user == null) {
        return <VehicleModel>[];
      }
      final List<dynamic> rows = await _client
          .from(SupabaseEndpoints.vehicles)
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      Helpers.logApiResponse(source: 'vehicles.select', data: rows);
      return rows
          .map(
            (dynamic row) => VehicleModel.fromJson(row as Map<String, dynamic>),
          )
          .toList();
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to load vehicles.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Persists a new vehicle and returns the created record.
  Future<VehicleModel> addVehicle(VehicleModel vehicle) async {
    try {
      if (_supabaseService.isConfigured && _supabaseService.client != null) {
        final String userId = _requireCurrentUserId(_currentUser);
        final Map<String, dynamic> row = await _client
            .from(SupabaseEndpoints.vehicles)
            .insert(vehicle.toCreateJson()..['user_id'] = userId)
            .select()
            .single();
        Helpers.logApiResponse(source: 'vehicles.insert', data: row);
        return VehicleModel.fromJson(row);
      }
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to add a vehicle.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
    throw StateError('Unable to add a vehicle.');
  }

  /// Fetches saved addresses for the current profile.
  Future<List<SavedAddressModel>> fetchSavedAddresses() async {
    if (!_supabaseService.isConfigured || _supabaseService.client == null) {
      return <SavedAddressModel>[];
    }
    final User? user = _currentUser;
    if (user == null) {
      return <SavedAddressModel>[];
    }
    try {
      final List<Map<String, dynamic>> rows = await _client
          .from(SupabaseEndpoints.savedAddresses)
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      Helpers.logApiResponse(
        source: '${SupabaseEndpoints.savedAddresses}.select',
        data: rows,
      );
      return rows.map(SavedAddressModel.fromJson).toList();
    } on PostgrestException catch (error, stackTrace) {
      if (_isMissingTable(error, SupabaseEndpoints.savedAddresses)) {
        Helpers.logger.w(
          'Supabase table ${SupabaseEndpoints.savedAddresses} is unavailable.',
          error: error,
          stackTrace: stackTrace,
        );
        return <SavedAddressModel>[];
      }
      rethrow;
    }
  }

  /// Fetches available payment methods from Supabase.
  Future<List<PaymentMethodModel>> fetchPaymentMethods() async {
    final List<PaymentMethodModel> methods =
        await _fetchProfileList<PaymentMethodModel>(
          table: SupabaseEndpoints.paymentMethods,
          orderBy: 'sort_order',
          parser: PaymentMethodModel.fromJson,
          requiresUser: false,
          ascending: true,
        );
    return methods.where((PaymentMethodModel item) {
      return item.isSupported;
    }).toList();
  }

  Future<List<T>> _fetchProfileList<T>({
    required String table,
    required String orderBy,
    required T Function(Map<String, dynamic> json) parser,
    bool requiresUser = true,
    bool ascending = false,
  }) async {
    if (!_supabaseService.isConfigured || _supabaseService.client == null) {
      return <T>[];
    }
    if (requiresUser && _supabaseService.client!.auth.currentUser == null) {
      return <T>[];
    }
    try {
      final List<Map<String, dynamic>> rows = await _client
          .from(table)
          .select()
          .order(orderBy, ascending: ascending);
      Helpers.logApiResponse(source: '$table.select', data: rows);
      return rows.map(parser).toList();
    } on PostgrestException catch (error, stackTrace) {
      if (_isMissingTable(error, table)) {
        Helpers.logger.w(
          'Supabase table $table is unavailable.',
          error: error,
          stackTrace: stackTrace,
        );
        return <T>[];
      }
      rethrow;
    }
  }
}
