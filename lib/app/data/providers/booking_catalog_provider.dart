part of 'booking_provider.dart';

extension BookingCatalogProvider on BookingProvider {
  /// Fetches the quick services displayed outside the home screen.
  Future<List<ServiceModel>> fetchQuickServices() {
    return _fetchPublicList<ServiceModel>(
      table: SupabaseEndpoints.services,
      orderBy: 'price',
      parser: ServiceModel.fromJson,
    );
  }

  /// Fetches washer cards for non-home catalog screens.
  Future<List<WasherModel>> fetchWashers() {
    return _fetchPublicList<WasherModel>(
      table: SupabaseEndpoints.washers,
      orderBy: 'created_at',
      parser: WasherModel.fromJson,
    );
  }

  /// Fetches nearby washers from the dedicated nearby washer RPC.
  Future<List<WasherModel>> fetchNearbyWashers({
    required double latitude,
    required double longitude,
  }) async {
    if (!_supabaseService.isConfigured || _supabaseService.client == null) {
      return <WasherModel>[];
    }
    try {
      final Object? response = await _client.rpc(
        SupabaseEndpoints.nearbyWashersRpc,
        params: <String, dynamic>{
          'user_lat': latitude,
          'user_lng': longitude,
          'radius_meters': 1000,
        },
      );
      final List<dynamic> rows = response as List<dynamic>? ?? <dynamic>[];
      Helpers.logApiResponse(
        source: 'Home.rpc.${SupabaseEndpoints.nearbyWashersRpc}',
        data: rows,
      );
      return rows.map((dynamic row) {
        return WasherModel.fromJson(
          Map<String, dynamic>.from(row as Map<dynamic, dynamic>),
        );
      }).toList();
    } on PostgrestException catch (error, stackTrace) {
      if (_isMissingRpc(error, SupabaseEndpoints.nearbyWashersRpc)) {
        Helpers.logger.w(
          'Supabase nearby_washers RPC is unavailable.',
          error: error,
          stackTrace: stackTrace,
        );
        return <WasherModel>[];
      }
      rethrow;
    }
  }

  /// Fetches bookable service packages for the booking flow.
  Future<List<PackageModel>> fetchPackages() {
    return _fetchPublicList<PackageModel>(
      table: SupabaseEndpoints.servicePackages,
      orderBy: 'price',
      parser: PackageModel.fromJson,
    );
  }

  /// Fetches customer location options for the booking flow.
  Future<List<LocationModel>> fetchLocations() {
    return _fetchPublicList<LocationModel>(
      table: SupabaseEndpoints.serviceLocations,
      orderBy: 'created_at',
      parser: LocationModel.fromJson,
    );
  }

  /// Fetches available schedule slots for the booking flow.
  Future<List<TimeSlotModel>> fetchTimeSlots() async {
    final List<TimeSlotModel> slots = await _fetchPublicList<TimeSlotModel>(
      table: SupabaseEndpoints.timeSlots,
      orderBy: 'sort_order',
      parser: TimeSlotModel.fromJson,
      fallbackData: BookingFlowSeedData.timeSlots,
    );
    return BookingTimeSlotUtils.normalize(slots);
  }

  /// Fetches supported payment methods for the booking flow.
  Future<List<PaymentMethodModel>> fetchPaymentMethods() async {
    final List<PaymentMethodModel> methods =
        await _fetchPublicList<PaymentMethodModel>(
          table: SupabaseEndpoints.paymentMethods,
          orderBy: 'created_at',
          parser: PaymentMethodModel.fromJson,
        );
    final List<PaymentMethodModel> supported = methods.where((
      PaymentMethodModel item,
    ) {
      return item.isSupported;
    }).toList();
    if (supported.any((PaymentMethodModel item) {
      return item.id == AppStrings.stripePaymentMethodId;
    })) {
      return supported;
    }
    return <PaymentMethodModel>[
      PaymentMethodModel(
        id: AppStrings.stripePaymentMethodId,
        title: AppStrings.stripe,
        subtitle: AppStrings.stripeCard,
        iconKey: 'card',
        isSelected: !supported.any((PaymentMethodModel item) {
          return item.isSelected;
        }),
      ),
      ...supported,
    ];
  }
}
