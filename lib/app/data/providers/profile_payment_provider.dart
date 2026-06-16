part of 'profile_provider.dart';

extension ProfilePaymentProvider on ProfileProvider {
  /// Fetches payment slips from saved Stripe payment purchases.
  Future<List<PaymentSlipModel>> fetchPaymentSlips() {
    return _fetchProfileList<PaymentSlipModel>(
      table: SupabaseEndpoints.paymentSlips,
      orderBy: 'issued_at',
      parser: PaymentSlipModel.fromJson,
    );
  }

  /// Fetches detailed Stripe receipt data for a paid slip.
  Future<PaymentSlipModel> fetchPaymentSlipDetails(
    PaymentSlipModel slip,
  ) async {
    if (slip.paymentIntentId.trim().isEmpty) {
      return slip;
    }
    if (!_supabaseService.isConfigured || _supabaseService.client == null) {
      throw StateError(AppStrings.stripeBackendUnavailable);
    }
    try {
      final FunctionResponse response = await _client.functions.invoke(
        AppStrings.stripePaymentSlipFunction,
        body: <String, String>{'payment_intent_id': slip.paymentIntentId},
      );
      final Object? data = response.data;
      Helpers.logApiResponse(
        source: 'Stripe.${AppStrings.stripePaymentSlipFunction}',
        data: data,
      );
      if (data is Map) {
        return PaymentSlipModel.fromJson(Map<String, dynamic>.from(data));
      }
      return slip;
    } on FunctionException catch (error, stackTrace) {
      Helpers.logApiError(
        source: 'Stripe.${AppStrings.stripePaymentSlipFunction}',
        error: error,
        stackTrace: stackTrace,
      );
      if (_isUnavailablePaymentFunction(error)) {
        return slip;
      }
      throw StateError(AppStrings.genericError);
    }
  }

  /// Fetches account history entries from saved Stripe payment purchases.
  Future<List<AccountHistoryModel>> fetchAccountHistory() async {
    final List<AccountHistoryModel> history =
        await _fetchProfileList<AccountHistoryModel>(
          table: SupabaseEndpoints.accountHistory,
          orderBy: 'created_at',
          parser: AccountHistoryModel.fromJson,
        );
    if (history.isNotEmpty) {
      return history;
    }
    final List<PaymentSlipModel> slips = await fetchPaymentSlips();
    return slips.map(_historyFromPayment).toList();
  }

  AccountHistoryModel _historyFromPayment(PaymentSlipModel slip) {
    final String title = slip.packageName.isEmpty
        ? AppStrings.payment
        : slip.packageName;
    return AccountHistoryModel(
      id: slip.id,
      eventType: AppStrings.payment.toLowerCase(),
      title: title,
      description: _paymentHistoryDescription(slip),
      createdAt: slip.issuedAt,
    );
  }

  String _paymentHistoryDescription(PaymentSlipModel slip) {
    final List<String> parts = <String>[Helpers.formatCurrency(slip.amount)];
    if (slip.bookingId.isNotEmpty) {
      parts.add('${AppStrings.bookingLabel} ${slip.bookingId}');
    }
    if (slip.packageDescription.isNotEmpty) {
      parts.add(slip.packageDescription);
    }
    return parts.join(' - ');
  }

  bool _isUnavailablePaymentFunction(FunctionException error) {
    final String detailText = '${error.status} ${error.details}'.toLowerCase();
    return error.status == 404 ||
        detailText.contains('not_found') ||
        detailText.contains('function');
  }
}
