part of 'profile_provider.dart';

extension ProfileMutationProvider on ProfileProvider {
  ApiService get _apiService => Get.find<ApiService>();

  /// Updates editable profile fields for the current user.
  Future<UserModel> updateProfile(UserModel profile) async {
    final String userId = _requireCurrentUserId(_currentUser);
    final Map<String, dynamic> payload = profile.toProfileUpdateJson();
    try {
      final Object? data = (await _apiService.patch<Object?>(
        SupabaseEndpoints.profiles,
        data: payload,
        params: <String, dynamic>{'id': 'eq.$userId'},
        headers: <String, String>{'Prefer': 'return=representation'},
      )).data;
      final List<Map<String, dynamic>> rows = _responseRows(data);
      Helpers.logApiResponse(source: 'profiles.patch', data: rows);
      if (rows.isEmpty) {
        return profile.copyWith(id: userId);
      }
      final UserModel updated = UserModel.fromJson(rows.first);
      return updated.copyWith(
        id: updated.id.isEmpty ? userId : updated.id,
        name: updated.name.isEmpty ? profile.name : updated.name,
        email: updated.email.isEmpty ? profile.email : updated.email,
        phone: updated.phone.isEmpty ? profile.phone : updated.phone,
        avatarUrl: updated.avatarUrl.isEmpty
            ? profile.avatarUrl
            : updated.avatarUrl,
        tier: updated.tier.isEmpty ? profile.tier : updated.tier,
      );
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to update the profile.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Creates a new saved address for the current user.
  Future<SavedAddressModel> addSavedAddress(SavedAddressModel address) async {
    final String userId = _requireCurrentUserId(_currentUser);
    final Map<String, dynamic> payload = address
        .copyWith(userId: userId)
        .toCreateJson();
    try {
      final Object? data = (await _apiService.post<Object?>(
        SupabaseEndpoints.savedAddresses,
        data: payload,
        headers: <String, String>{'Prefer': 'return=representation'},
      )).data;
      final List<Map<String, dynamic>> rows = _responseRows(data);
      Helpers.logApiResponse(source: 'saved_addresses.post', data: rows);
      if (rows.isEmpty) {
        return address.copyWith(userId: userId);
      }
      final SavedAddressModel created = SavedAddressModel.fromJson(rows.first);
      return created.copyWith(userId: created.userId.isEmpty ? userId : null);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to add a saved address.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Updates an existing saved address for the current user.
  Future<SavedAddressModel> updateSavedAddress(
    SavedAddressModel address,
  ) async {
    final String userId = _requireCurrentUserId(_currentUser);
    try {
      final Object? data = (await _apiService.patch<Object?>(
        SupabaseEndpoints.savedAddresses,
        data: address.toUpdateJson(),
        params: <String, dynamic>{
          'id': 'eq.${address.id}',
          'user_id': 'eq.$userId',
        },
        headers: <String, String>{'Prefer': 'return=representation'},
      )).data;
      final List<Map<String, dynamic>> rows = _responseRows(data);
      Helpers.logApiResponse(source: 'saved_addresses.patch', data: rows);
      if (rows.isEmpty) {
        return address;
      }
      final SavedAddressModel updated = SavedAddressModel.fromJson(rows.first);
      return updated.copyWith(
        userId: updated.userId.isEmpty ? address.userId : updated.userId,
      );
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to update the saved address.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Deletes a saved address for the current user.
  Future<void> deleteSavedAddress(String addressId) async {
    final String userId = _requireCurrentUserId(_currentUser);
    try {
      await _apiService.delete<Object?>(
        SupabaseEndpoints.savedAddresses,
        params: <String, dynamic>{
          'id': 'eq.$addressId',
          'user_id': 'eq.$userId',
        },
      );
      Helpers.logApiResponse(
        source: 'saved_addresses.delete',
        data: <String, String>{'id': addressId},
      );
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to delete the saved address.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  /// Uploads a new profile avatar and returns its public URL.
  Future<String> uploadProfileAvatar({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final String userId = _requireCurrentUserId(_currentUser);
    final SupabaseClient? client = _supabaseService.client;
    if (!_supabaseService.isConfigured || client == null) {
      throw StateError(AppStrings.genericError);
    }
    final String extension = _fileExtension(fileName);
    final String path =
        '$userId/avatar_${DateTime.now().millisecondsSinceEpoch}.$extension';
    try {
      await client.storage
          .from(SupabaseEndpoints.profileAvatarsBucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _contentType(extension),
            ),
          );
      return client.storage
          .from(SupabaseEndpoints.profileAvatarsBucket)
          .getPublicUrl(path);
    } catch (error, stackTrace) {
      Helpers.logger.e(
        'Unable to upload the profile avatar.',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  String _fileExtension(String fileName) {
    final int dotIndex = fileName.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == fileName.length - 1) {
      return 'jpg';
    }
    return fileName.substring(dotIndex + 1).toLowerCase();
  }

  String _contentType(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }
}
