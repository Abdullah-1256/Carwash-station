import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';

class PaymentSlipModel extends Equatable {
  const PaymentSlipModel({
    required this.id,
    required this.bookingId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.slipUrl,
    this.packageId = '',
    this.packageName = '',
    this.packageDescription = '',
    this.paymentIntentId = '',
    this.receiptUrl = '',
    this.cardBrand = '',
    this.cardLast4 = '',
    this.paymentMethodType = '',
    this.schedule = '',
    this.location = '',
    this.vehicleName = '',
    this.vehiclePlate = '',
    this.bookingStatus = '',
    this.bookingPaymentStatus = '',
    this.issuedAt,
  });

  final double amount;
  final String id, bookingId, currency, status, slipUrl, packageId;
  final String packageName, packageDescription, paymentIntentId;
  final String receiptUrl, cardBrand, cardLast4, paymentMethodType;
  final String schedule, location, vehicleName, vehiclePlate;
  final String bookingStatus, bookingPaymentStatus;
  final DateTime? issuedAt;

  /// Creates a payment slip model from a JSON object.
  factory PaymentSlipModel.fromJson(Map<String, dynamic> json) {
    return PaymentSlipModel(
      id: json['id'] as String? ?? '',
      bookingId: json['booking_id'] as String? ?? '',
      amount: (json['amount'] as num? ?? 0).toDouble(),
      currency: json['currency'] as String? ?? 'pkr',
      status: json['status'] as String? ?? '',
      slipUrl: json['slip_url'] as String? ?? '',
      packageId: json['package_id'] as String? ?? '',
      packageName: json['package_name'] as String? ?? '',
      packageDescription: json['package_description'] as String? ?? '',
      paymentIntentId: json['payment_intent_id'] as String? ?? '',
      receiptUrl: json['receipt_url'] as String? ?? '',
      cardBrand: json['card_brand'] as String? ?? '',
      cardLast4: json['card_last4'] as String? ?? '',
      paymentMethodType: json['payment_method_type'] as String? ?? '',
      schedule: json['schedule'] as String? ?? '',
      location: json['location'] as String? ?? json['address'] as String? ?? '',
      vehicleName: json['vehicle'] as String? ?? '',
      vehiclePlate: json['vehicle_plate'] as String? ?? '',
      bookingStatus: json['booking_status'] as String? ?? '',
      bookingPaymentStatus: json['booking_payment_status'] as String? ?? '',
      issuedAt: Helpers.parseSupabaseDateTime(
        json['issued_at'] ?? json['created_at'],
      ),
    );
  }

  /// Serializes the payment slip model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'booking_id': bookingId,
      'amount': amount,
      'currency': currency,
      'status': status,
      'slip_url': slipUrl,
      'package_id': packageId,
      'package_name': packageName,
      'package_description': packageDescription,
      'payment_intent_id': paymentIntentId,
      'receipt_url': receiptUrl,
      'card_brand': cardBrand,
      'card_last4': cardLast4,
      'payment_method_type': paymentMethodType,
      'schedule': schedule,
      'location': location,
      'vehicle': vehicleName,
      'vehicle_plate': vehiclePlate,
      'booking_status': bookingStatus,
      'booking_payment_status': bookingPaymentStatus,
      'issued_at': Helpers.toSupabaseIsoString(issuedAt),
    };
  }

  /// Returns true when the slip is backed by a Stripe PaymentIntent.
  bool get isStripePayment => paymentIntentId.trim().isNotEmpty;

  /// Returns true when the Stripe payment succeeded.
  bool get isPaid {
    final String normalized = status.trim().toLowerCase();
    return normalized == AppStrings.paymentPaid.toLowerCase() ||
        normalized == 'succeeded';
  }

  /// Returns the best available vehicle identifier for receipt summaries.
  String get vehicleLabel {
    if (vehiclePlate.trim().isNotEmpty) {
      return vehiclePlate;
    }
    if (vehicleName.trim().isNotEmpty) {
      return vehicleName;
    }
    if (packageName.trim().isNotEmpty) {
      return packageName;
    }
    return bookingId;
  }

  /// Returns a new model with the provided overrides.
  PaymentSlipModel copyWith({
    String? id,
    String? bookingId,
    double? amount,
    String? currency,
    String? status,
    String? slipUrl,
    String? packageId,
    String? packageName,
    String? packageDescription,
    String? paymentIntentId,
    String? receiptUrl,
    String? cardBrand,
    String? cardLast4,
    String? paymentMethodType,
    String? schedule,
    String? location,
    String? vehicleName,
    String? vehiclePlate,
    String? bookingStatus,
    String? bookingPaymentStatus,
    DateTime? issuedAt,
  }) {
    return PaymentSlipModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      slipUrl: slipUrl ?? this.slipUrl,
      packageId: packageId ?? this.packageId,
      packageName: packageName ?? this.packageName,
      packageDescription: packageDescription ?? this.packageDescription,
      paymentIntentId: paymentIntentId ?? this.paymentIntentId,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      cardBrand: cardBrand ?? this.cardBrand,
      cardLast4: cardLast4 ?? this.cardLast4,
      paymentMethodType: paymentMethodType ?? this.paymentMethodType,
      schedule: schedule ?? this.schedule,
      location: location ?? this.location,
      vehicleName: vehicleName ?? this.vehicleName,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      bookingPaymentStatus: bookingPaymentStatus ?? this.bookingPaymentStatus,
      issuedAt: issuedAt ?? this.issuedAt,
    );
  }

  @override
  List<Object?> get props {
    return <Object?>[
      id,
      bookingId,
      amount,
      currency,
      status,
      slipUrl,
      packageId,
      packageName,
      packageDescription,
      paymentIntentId,
      receiptUrl,
      cardBrand,
      cardLast4,
      paymentMethodType,
      schedule,
      location,
      vehicleName,
      vehiclePlate,
      bookingStatus,
      bookingPaymentStatus,
      issuedAt,
    ];
  }
}
