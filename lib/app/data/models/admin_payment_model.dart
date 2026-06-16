import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';

class AdminPaymentModel extends Equatable {
  const AdminPaymentModel({
    required this.id,
    required this.bookingId,
    required this.customerName,
    required this.customerEmail,
    required this.amount,
    required this.paymentMethod,
    required this.status,
    this.serviceName = '',
    this.stripePaymentIntentId = '',
    this.createdAt,
    this.scheduledAt,
  });

  final String id;
  final String bookingId;
  final String customerName;
  final String customerEmail;
  final double amount;
  final String paymentMethod;
  final String status;
  final String serviceName;
  final String stripePaymentIntentId;
  final DateTime? createdAt;
  final DateTime? scheduledAt;

  /// Creates an admin payment model from a JSON object.
  factory AdminPaymentModel.fromJson(Map<String, dynamic> json) {
    return AdminPaymentModel(
      id: json['id'] as String? ?? '',
      bookingId: json['booking_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      customerEmail: json['customer_email'] as String? ?? '',
      amount: (json['amount'] as num? ?? 0).toDouble(),
      paymentMethod: json['payment_method'] as String? ?? '',
      status: json['status'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      stripePaymentIntentId:
          json['stripe_payment_intent_id'] as String? ??
          json['payment_intent_id'] as String? ??
          '',
      createdAt: Helpers.parseSupabaseDateTime(json['created_at']),
      scheduledAt: Helpers.parseSupabaseDateTime(json['scheduled_at']),
    );
  }

  /// Serializes the admin payment model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_id': bookingId,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'amount': amount,
      'payment_method': paymentMethod,
      'status': status,
      'service_name': serviceName,
      'stripe_payment_intent_id': stripePaymentIntentId,
      'created_at': Helpers.toSupabaseIsoString(createdAt),
      'scheduled_at': Helpers.toSupabaseIsoString(scheduledAt),
    };
  }

  /// Returns true when the payment was captured successfully.
  bool get isPaid {
    return const <String>{
      'paid',
      'completed',
      'success',
      'successful',
      'succeeded',
    }.contains(status.trim().toLowerCase());
  }

  /// Returns true when the payment method is Stripe.
  bool get isStripe {
    return paymentMethod.trim().toLowerCase().contains('stripe') ||
        stripePaymentIntentId.trim().isNotEmpty;
  }

  /// Returns true when the payment method is cash.
  bool get isCash => paymentMethod.trim().toLowerCase().contains('cash');

  /// Returns a human-readable payment method label.
  String get paymentMethodLabel {
    if (paymentMethod.trim().isEmpty && stripePaymentIntentId.trim().isNotEmpty) {
      return 'Stripe';
    }
    return _humanizeValue(paymentMethod);
  }

  /// Returns a human-readable payment status label.
  String get statusLabel => isPaid ? 'Paid' : 'Unpaid';

  /// Returns a new model with the provided overrides.
  AdminPaymentModel copyWith({
    String? id,
    String? bookingId,
    String? customerName,
    String? customerEmail,
    double? amount,
    String? paymentMethod,
    String? status,
    String? serviceName,
    String? stripePaymentIntentId,
    DateTime? createdAt,
    DateTime? scheduledAt,
  }) {
    return AdminPaymentModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      serviceName: serviceName ?? this.serviceName,
      stripePaymentIntentId:
          stripePaymentIntentId ?? this.stripePaymentIntentId,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    bookingId,
    customerName,
    customerEmail,
    amount,
    paymentMethod,
    status,
    serviceName,
    stripePaymentIntentId,
    createdAt,
    scheduledAt,
  ];

  static String _humanizeValue(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '-';
    }
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1).toLowerCase()}';
  }
}
