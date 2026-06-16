part of 'profile_controller.dart';

extension ProfileControllerPaymentSlipData on ProfileController {
  /// Builds payment slips from paid Stripe bookings.
  List<PaymentSlipModel> paymentSlipsFromBookings(List<BookingModel> bookings) {
    return bookings
        .map(_paymentSlipFromBooking)
        .where(isPaidStripePaymentSlip)
        .toList();
  }

  /// Merges server-provided slips with booking-derived fallback data.
  List<PaymentSlipModel> mergePaymentSlips({
    required List<BookingModel> bookings,
    required List<PaymentSlipModel> remoteSlips,
  }) {
    final Map<String, PaymentSlipModel> bookingSlipByKey =
        <String, PaymentSlipModel>{
          for (final PaymentSlipModel slip in paymentSlipsFromBookings(
            bookings,
          ))
            _paymentSlipKey(slip): slip,
        };
    final Map<String, PaymentSlipModel> merged = <String, PaymentSlipModel>{};
    for (final PaymentSlipModel remoteSlip in remoteSlips) {
      final String key = _paymentSlipKey(remoteSlip);
      merged[key] = _mergeSlip(
        remote: remoteSlip,
        fallback: bookingSlipByKey[key],
      );
    }
    for (final MapEntry<String, PaymentSlipModel> entry
        in bookingSlipByKey.entries) {
      merged.putIfAbsent(entry.key, () => entry.value);
    }
    final List<PaymentSlipModel> slips = merged.values.toList();
    slips.sort((PaymentSlipModel a, PaymentSlipModel b) {
      final DateTime aDate =
          a.issuedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime bDate =
          b.issuedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    return slips.where(isPaidStripePaymentSlip).toList();
  }

  /// Returns true when a slip is a paid Stripe transaction.
  bool isPaidStripePaymentSlip(PaymentSlipModel slip) {
    return slip.isPaid &&
        (slip.paymentIntentId.trim().isNotEmpty ||
            slip.receiptUrl.trim().isNotEmpty ||
            slip.paymentMethodType.trim().toLowerCase() == 'card');
  }

  PaymentSlipModel _paymentSlipFromBooking(BookingModel booking) {
    return PaymentSlipModel(
      id: booking.id,
      bookingId: booking.id,
      amount: booking.amount,
      currency: 'pkr',
      status: _resolvedBookingPaymentStatus(booking),
      slipUrl: '',
      packageId: booking.packageId,
      packageName: _packageLabel(booking.packageId),
      paymentIntentId: booking.stripePaymentIntentId,
      schedule: booking.schedule,
      location: booking.address,
      vehicleName: booking.vehicle,
      vehiclePlate: booking.vehiclePlate,
      bookingStatus: booking.status,
      bookingPaymentStatus: booking.paymentStatus,
      issuedAt: booking.createdAt,
    );
  }

  PaymentSlipModel _mergeSlip({
    required PaymentSlipModel remote,
    PaymentSlipModel? fallback,
  }) {
    if (fallback == null) {
      return remote;
    }
    return remote.copyWith(
      id: remote.id.isEmpty ? fallback.id : remote.id,
      bookingId: remote.bookingId.isEmpty
          ? fallback.bookingId
          : remote.bookingId,
      amount: remote.amount == 0 ? fallback.amount : remote.amount,
      status: remote.status.isEmpty ? fallback.status : remote.status,
      packageId: remote.packageId.isEmpty
          ? fallback.packageId
          : remote.packageId,
      packageName: remote.packageName.isEmpty
          ? fallback.packageName
          : remote.packageName,
      packageDescription: remote.packageDescription.isEmpty
          ? fallback.packageDescription
          : remote.packageDescription,
      paymentIntentId: remote.paymentIntentId.isEmpty
          ? fallback.paymentIntentId
          : remote.paymentIntentId,
      receiptUrl: remote.receiptUrl.isEmpty
          ? fallback.receiptUrl
          : remote.receiptUrl,
      paymentMethodType: remote.paymentMethodType.isEmpty
          ? fallback.paymentMethodType
          : remote.paymentMethodType,
      schedule: remote.schedule.isEmpty ? fallback.schedule : remote.schedule,
      location: remote.location.isEmpty ? fallback.location : remote.location,
      vehicleName: remote.vehicleName.isEmpty
          ? fallback.vehicleName
          : remote.vehicleName,
      vehiclePlate: remote.vehiclePlate.isEmpty
          ? fallback.vehiclePlate
          : remote.vehiclePlate,
      bookingStatus: remote.bookingStatus.isEmpty
          ? fallback.bookingStatus
          : remote.bookingStatus,
      bookingPaymentStatus: remote.bookingPaymentStatus.isEmpty
          ? fallback.bookingPaymentStatus
          : remote.bookingPaymentStatus,
      issuedAt: remote.issuedAt ?? fallback.issuedAt,
    );
  }

  String _paymentSlipKey(PaymentSlipModel slip) {
    if (slip.paymentIntentId.trim().isNotEmpty) {
      return slip.paymentIntentId;
    }
    if (slip.bookingId.trim().isNotEmpty) {
      return slip.bookingId;
    }
    return slip.id;
  }

  String _resolvedBookingPaymentStatus(BookingModel booking) {
    final String normalizedStatus = booking.paymentStatus.trim();
    if (normalizedStatus.isNotEmpty &&
        normalizedStatus.toLowerCase() !=
            AppStrings.paymentPending.toLowerCase()) {
      return normalizedStatus;
    }
    if (booking.stripePaymentIntentId.trim().isNotEmpty) {
      return AppStrings.paymentPaid;
    }
    return normalizedStatus;
  }

  String _packageLabel(String packageId) {
    if (packageId.trim().isEmpty) {
      return '';
    }
    return packageId
        .split('_')
        .where((String part) => part.trim().isNotEmpty)
        .map(
          (String part) =>
              '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}
