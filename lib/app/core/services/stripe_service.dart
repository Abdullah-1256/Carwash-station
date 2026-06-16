import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';

class StripeService extends GetxService {
  bool _isConfigured = false;

  /// Returns true when the app has a usable Stripe publishable key.
  bool get isConfigured => _isConfigured;

  /// Initializes Stripe with the publishable key from environment variables.
  Future<StripeService> init() async {
    final String publishableKey =
        dotenv.env[AppStrings.stripePublishableKeyEnv]?.trim() ?? '';
    if (publishableKey.isEmpty) {
      Helpers.logger.w(AppStrings.stripePaymentUnavailable);
      return this;
    }
    if (kIsWeb) {
      Helpers.logger.w(AppStrings.stripePaymentUnavailable);
      return this;
    }

    Stripe.publishableKey = publishableKey;
    await Stripe.instance.applySettings();
    _isConfigured = true;
    return this;
  }

  /// Presents Stripe PaymentSheet for the supplied PaymentIntent client secret.
  Future<void> presentPaymentSheet({required String clientSecret}) async {
    if (!_isConfigured || clientSecret.trim().isEmpty) {
      throw StateError(AppStrings.stripePaymentUnavailable);
    }
    await Stripe.instance.initPaymentSheet(
      paymentSheetParameters: SetupPaymentSheetParameters(
        merchantDisplayName: AppStrings.appName,
        paymentIntentClientSecret: clientSecret,
      ),
    );
    await Stripe.instance.presentPaymentSheet();
  }
}
