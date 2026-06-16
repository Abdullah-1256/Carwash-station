import 'package:carwash/app/data/models/payment_intent_model.dart';
import 'package:carwash/app/data/providers/payment_provider.dart';

abstract class IPaymentRepository {
  /// Creates a Stripe PaymentIntent and returns its client secret.
  Future<PaymentIntentModel> createPaymentIntent({
    required int amount,
    required String currency,
    required String bookingReference,
    required String packageId,
  });
}

class PaymentRepository implements IPaymentRepository {
  PaymentRepository(this._provider);

  final PaymentProvider _provider;

  @override
  /// Creates a Stripe PaymentIntent and returns its client secret.
  Future<PaymentIntentModel> createPaymentIntent({
    required int amount,
    required String currency,
    required String bookingReference,
    required String packageId,
  }) {
    return _provider.createPaymentIntent(
      amount: amount,
      currency: currency,
      bookingReference: bookingReference,
      packageId: packageId,
    );
  }
}
