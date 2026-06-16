import 'package:equatable/equatable.dart';

class PaymentIntentModel extends Equatable {
  const PaymentIntentModel({
    required this.clientSecret,
    required this.paymentIntentId,
  });

  final String clientSecret;
  final String paymentIntentId;

  /// Creates a payment intent model from Stripe server response JSON.
  factory PaymentIntentModel.fromJson(Map<String, dynamic> json) {
    return PaymentIntentModel(
      clientSecret: json['client_secret'] as String? ?? '',
      paymentIntentId: json['payment_intent_id'] as String? ?? '',
    );
  }

  /// Serializes the payment intent model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'client_secret': clientSecret,
      'payment_intent_id': paymentIntentId,
    };
  }

  /// Returns a new model with the provided overrides.
  PaymentIntentModel copyWith({String? clientSecret, String? paymentIntentId}) {
    return PaymentIntentModel(
      clientSecret: clientSecret ?? this.clientSecret,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
    );
  }

  @override
  List<Object?> get props => <Object?>[clientSecret, paymentIntentId];
}
