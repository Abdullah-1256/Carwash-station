import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';

class AdminBookingModel extends Equatable {
  const AdminBookingModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.serviceName,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.address,
    required this.vehicle,
    required this.vehiclePlate,
    required this.washerId,
    required this.washerName,
    required this.packageId,
    required this.price,
    this.stripePaymentIntentId = '',
    this.scheduledAt,
    this.createdAt,
    this.paymentDate,
  });

  final String id;
  final String userId;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String serviceName;
  final String status;
  final String paymentStatus;
  final String paymentMethod;
  final String address;
  final String vehicle;
  final String vehiclePlate;
  final String washerId;
  final String washerName;
  final String packageId;
  final double price;
  final String stripePaymentIntentId;
  final DateTime? scheduledAt;
  final DateTime? createdAt;
  final DateTime? paymentDate;

  /// Creates an admin booking model from a JSON object.
  factory AdminBookingModel.fromJson(Map<String, dynamic> json) {
    return AdminBookingModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      customerEmail: json['customer_email'] as String? ?? '',
      customerPhone: json['customer_phone'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      status: json['status'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? '',
      paymentMethod: json['payment_method'] as String? ?? '',
      address: json['address'] as String? ?? '',
      vehicle: json['vehicle'] as String? ?? '',
      vehiclePlate: json['vehicle_plate'] as String? ?? '',
      washerId: json['washer_id'] as String? ?? '',
      washerName: json['washer_name'] as String? ?? '',
      packageId: json['package_id'] as String? ?? '',
      price: (json['price'] as num? ?? 0).toDouble(),
      stripePaymentIntentId:
          json['stripe_payment_intent_id'] as String? ??
          json['payment_intent_id'] as String? ??
          '',
      scheduledAt: Helpers.parseSupabaseDateTime(json['scheduled_at']),
      createdAt: Helpers.parseSupabaseDateTime(json['created_at']),
      paymentDate: Helpers.parseSupabaseDateTime(json['payment_date']),
    );
  }

  /// Serializes the admin booking model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'customer_phone': customerPhone,
      'service_name': serviceName,
      'status': status,
      'payment_status': paymentStatus,
      'payment_method': paymentMethod,
      'address': address,
      'vehicle': vehicle,
      'vehicle_plate': vehiclePlate,
      'washer_id': washerId,
      'washer_name': washerName,
      'package_id': packageId,
      'price': price,
      'stripe_payment_intent_id': stripePaymentIntentId,
      'scheduled_at': Helpers.toSupabaseIsoString(scheduledAt),
      'created_at': Helpers.toSupabaseIsoString(createdAt),
      'payment_date': Helpers.toSupabaseIsoString(paymentDate),
    };
  }

  /// Returns true when the linked payment has been settled.
  bool get isPaid => const <String>{
    'paid',
    'completed',
    'success',
    'successful',
    'succeeded',
  }.contains(paymentStatus.trim().toLowerCase());

  /// Returns a human-readable payment status label.
  String get paymentStatusLabel => isPaid ? 'Paid' : 'Unpaid';

  /// Returns the formatted payment method label.
  String get paymentMethodLabel =>
      paymentMethod.trim().isEmpty && stripePaymentIntentId.trim().isNotEmpty
      ? 'Stripe'
      : _humanizeValue(paymentMethod);

  /// Returns the formatted package label.
  String get packageLabel => _humanizeValue(packageId);

  /// Returns a new model with the provided overrides.
  AdminBookingModel copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? serviceName,
    String? status,
    String? paymentStatus,
    String? paymentMethod,
    String? address,
    String? vehicle,
    String? vehiclePlate,
    String? washerId,
    String? washerName,
    String? packageId,
    double? price,
    String? stripePaymentIntentId,
    DateTime? scheduledAt,
    DateTime? createdAt,
    DateTime? paymentDate,
  }) {
    return AdminBookingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      serviceName: serviceName ?? this.serviceName,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      address: address ?? this.address,
      vehicle: vehicle ?? this.vehicle,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      washerId: washerId ?? this.washerId,
      washerName: washerName ?? this.washerName,
      packageId: packageId ?? this.packageId,
      price: price ?? this.price,
      stripePaymentIntentId:
          stripePaymentIntentId ?? this.stripePaymentIntentId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      createdAt: createdAt ?? this.createdAt,
      paymentDate: paymentDate ?? this.paymentDate,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    userId,
    customerName,
    customerEmail,
    customerPhone,
    serviceName,
    status,
    paymentStatus,
    paymentMethod,
    address,
    vehicle,
    vehiclePlate,
    washerId,
    washerName,
    packageId,
    price,
    stripePaymentIntentId,
    scheduledAt,
    createdAt,
    paymentDate,
  ];

  static String _humanizeValue(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return '-';
    return trimmed
        .split(RegExp(r'[_\-\s]+'))
        .where((String item) => item.isNotEmpty)
        .map((String item) {
          return '${item[0].toUpperCase()}${item.substring(1).toLowerCase()}';
        })
        .join(' ');
  }
}
