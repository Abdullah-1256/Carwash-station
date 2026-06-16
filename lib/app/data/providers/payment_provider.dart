import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/services/supabase_service.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:carwash/app/data/models/payment_intent_model.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentProvider {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();

  SupabaseClient get _client => _supabaseService.client!;

  /// Creates a Stripe PaymentIntent through the Supabase Edge Function.
  Future<PaymentIntentModel> createPaymentIntent({
    required int amount,
    required String currency,
    required String bookingReference,
    required String packageId,
  }) async {
    if (!_supabaseService.isConfigured || _supabaseService.client == null) {
      throw StateError(AppStrings.stripeBackendUnavailable);
    }

    try {
      final FunctionResponse response = await _client.functions.invoke(
        AppStrings.stripePaymentIntentFunction,
        body: <String, Object>{
          'amount': amount,
          'currency': currency,
          'booking_reference': bookingReference,
          'package_id': packageId,
        },
      );
      final Object? data = response.data;
      Helpers.logApiResponse(
        source: 'Stripe.${AppStrings.stripePaymentIntentFunction}',
        data: data,
      );
      if (data is Map) {
        final PaymentIntentModel intent = PaymentIntentModel.fromJson(
          Map<String, dynamic>.from(data),
        );
        if (intent.clientSecret.isNotEmpty) {
          return intent;
        }
      }
      throw StateError(AppStrings.stripePaymentFailed);
    } on FunctionException catch (error, stackTrace) {
      Helpers.logApiError(
        source: 'Stripe.${AppStrings.stripePaymentIntentFunction}',
        error: error,
        stackTrace: stackTrace,
      );
      _throwPaymentFunctionError(error);
    }
  }

  Never _throwPaymentFunctionError(FunctionException error) {
    if (error.status == 404 || _isMissingFunctionError(error.details)) {
      throw StateError(AppStrings.stripeBackendUnavailable);
    }
    throw StateError(AppStrings.stripePaymentFailed);
  }

  bool _isMissingFunctionError(Object? details) {
    if (details is! Map) {
      return false;
    }
    final Object? code = details['code'];
    final Object? message = details['message'];
    if (code == 'NOT_FOUND') {
      return true;
    }
    if (message is String &&
        message.toLowerCase().contains('function') &&
        message.toLowerCase().contains('not found')) {
      return true;
    }
    final String detailText = details.toString().toLowerCase();
    return detailText.contains('not_found') ||
        detailText.contains('requested function was not found');
  }
}
