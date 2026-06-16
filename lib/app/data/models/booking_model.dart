import 'package:carwash/app/core/utils/booking_schedule_parser.dart';
import 'package:carwash/app/core/utils/helpers.dart';
import 'package:equatable/equatable.dart';

class BookingModel extends Equatable {
  const BookingModel({
    required this.id,
    required this.status,
    required this.schedule,
    required this.address,
    required this.amount,
    required this.vehicle,
    required this.badges,
    this.packageId = '',
    this.paymentMethodId = '',
    this.paymentStatus = '',
    this.serviceName = '',
    this.vehiclePlate = '',
    this.notes = '',
    this.latitude,
    this.longitude,
    this.stripePaymentIntentId = '',
    this.createdAt,
    this.scheduledAt,
    this.notificationSent,
    this.notificationSentAt,
  });

  final String id;
  final String status;
  final String schedule;
  final String address;
  final double amount;
  final String vehicle;
  final List<String> badges;
  final String packageId;
  final String paymentMethodId;
  final String paymentStatus;
  final String serviceName;
  final String vehiclePlate;
  final String notes;
  final double? latitude;
  final double? longitude;
  final String stripePaymentIntentId;
  final DateTime? createdAt;
  final DateTime? scheduledAt;
  final bool? notificationSent;
  final DateTime? notificationSentAt;

  /// Creates a booking model from a JSON object.
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final DateTime? scheduledAt = Helpers.parseSupabaseDateTime(
      json['scheduled_at'],
    );
    final DateTime? serviceDateTime = Helpers.parseSupabaseDateTime(
      json['service_datetime'],
    );
    final String scheduleLabel = (json['schedule'] as String? ?? '').trim();
    final DateTime? displayScheduledAt = scheduledAt ?? serviceDateTime;
    final List<dynamic> rawBadges =
        json['badges'] as List<dynamic>? ?? <dynamic>[];
    return BookingModel(
      id: json['id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      schedule: scheduleLabel.isNotEmpty
          ? scheduleLabel
          : displayScheduledAt == null
          ? ''
          : BookingScheduleParser.formatLabel(displayScheduledAt),
      address: json['address'] as String? ?? '',
      amount: (json['amount'] as num? ?? 0).toDouble(),
      vehicle: json['vehicle'] as String? ?? '',
      badges: rawBadges.map((dynamic item) => item.toString()).toList(),
      packageId: json['package_id'] as String? ?? '',
      paymentMethodId: json['payment_method_id'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      vehiclePlate: json['vehicle_plate'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      stripePaymentIntentId: json['stripe_payment_intent_id'] as String? ?? '',
      createdAt: Helpers.parseSupabaseDateTime(json['created_at']),
      scheduledAt: scheduledAt,
      notificationSent: json['notification_sent'] as bool?,
      notificationSentAt: Helpers.parseSupabaseDateTime(
        json['notification_sent_at'],
      ),
    );
  }

  /// Serializes the booking model into JSON.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'status': status,
      'schedule': schedule,
      'address': address,
      'amount': amount,
      'vehicle': vehicle,
      'badges': badges,
      'package_id': packageId,
      'payment_method_id': paymentMethodId,
      'payment_status': paymentStatus,
      'service_name': serviceName,
      'vehicle_plate': vehiclePlate,
      'notes': notes,
      'latitude': latitude,
      'longitude': longitude,
      'stripe_payment_intent_id': stripePaymentIntentId,
      'created_at': Helpers.toSupabaseIsoString(createdAt),
      'scheduled_at': Helpers.toSupabaseIsoString(scheduledAt),
      'notification_sent': notificationSent,
      'notification_sent_at': Helpers.toSupabaseIsoString(notificationSentAt),
    };
  }

  /// Returns a new model with the provided overrides.
  BookingModel copyWith({
    String? id,
    String? status,
    String? schedule,
    String? address,
    double? amount,
    String? vehicle,
    List<String>? badges,
    String? packageId,
    String? paymentMethodId,
    String? paymentStatus,
    String? serviceName,
    String? vehiclePlate,
    String? notes,
    double? latitude,
    double? longitude,
    String? stripePaymentIntentId,
    DateTime? createdAt,
    DateTime? scheduledAt,
    bool? notificationSent,
    DateTime? notificationSentAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      status: status ?? this.status,
      schedule: schedule ?? this.schedule,
      address: address ?? this.address,
      amount: amount ?? this.amount,
      vehicle: vehicle ?? this.vehicle,
      badges: badges ?? this.badges,
      packageId: packageId ?? this.packageId,
      paymentMethodId: paymentMethodId ?? this.paymentMethodId,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      serviceName: serviceName ?? this.serviceName,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      notes: notes ?? this.notes,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      stripePaymentIntentId:
          stripePaymentIntentId ?? this.stripePaymentIntentId,
      createdAt: createdAt ?? this.createdAt,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      notificationSent: notificationSent ?? this.notificationSent,
      notificationSentAt: notificationSentAt ?? this.notificationSentAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    status,
    schedule,
    address,
    amount,
    vehicle,
    badges,
    packageId,
    paymentMethodId,
    paymentStatus,
    serviceName,
    vehiclePlate,
    notes,
    latitude,
    longitude,
    stripePaymentIntentId,
    createdAt,
    scheduledAt,
    notificationSent,
    notificationSentAt,
  ];
}
