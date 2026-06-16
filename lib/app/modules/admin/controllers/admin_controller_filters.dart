part of 'admin_controller.dart';

extension AdminControllerFilters on AdminController {
  /// Returns the status filter options supported by the bookings screen.
  List<String> get bookingStatusOptions => const <String>[
    AdminStrings.allStatuses,
    AdminStrings.statusUpcoming,
    AdminStrings.statusConfirmed,
    AdminStrings.statusCompleted,
    AdminStrings.statusCancelled,
  ];

  /// Returns the payment filter chips shown on the payments screen.
  List<String> get paymentFilterOptions => const <String>[
    AdminStrings.paymentFilterAll,
    AdminStrings.paymentFilterStripe,
    AdminStrings.paymentFilterCash,
    AdminStrings.paymentFilterPaid,
    AdminStrings.paymentFilterUnpaid,
  ];

  /// Returns the booking sort options shown in the filter row.
  List<String> get bookingSortOptions => const <String>[
    AdminStrings.newestFirst,
    AdminStrings.oldestFirst,
    AdminStrings.sortByStatus,
  ];

  /// Returns the booking list after applying search, filters, and sorting.
  List<AdminBookingModel> get filteredBookings {
    final Iterable<AdminBookingModel> matches = bookings.where((
      AdminBookingModel item,
    ) {
      final bool matchesSearch = item.customerName.toLowerCase().contains(
        bookingSearchQuery.value.trim().toLowerCase(),
      );
      final bool matchesStatus =
          selectedBookingStatus.value == AdminStrings.allStatuses ||
          _normalizedStatus(item.status) ==
              _normalizedStatus(selectedBookingStatus.value);
      final bool matchesDate =
          selectedBookingDate.value == null ||
          Helpers.isSamePakistanDate(
            item.scheduledAt,
            selectedBookingDate.value,
          );
      return matchesSearch && matchesStatus && matchesDate;
    });
    final List<AdminBookingModel> sorted = matches.toList();
    if (selectedBookingSort.value == AdminStrings.oldestFirst) {
      sorted.sort((AdminBookingModel left, AdminBookingModel right) {
        return (left.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              right.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
      });
      return sorted;
    }
    if (selectedBookingSort.value == AdminStrings.sortByStatus) {
      sorted.sort((AdminBookingModel left, AdminBookingModel right) {
        return _normalizedStatus(
          left.status,
        ).compareTo(_normalizedStatus(right.status));
      });
      return sorted;
    }
    sorted.sort((AdminBookingModel left, AdminBookingModel right) {
      return (right.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(
            left.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0),
          );
    });
    return sorted;
  }

  /// Returns the filtered payment list for the payments screen.
  List<AdminPaymentModel> get filteredPayments {
    return payments.where((AdminPaymentModel item) {
      final bool matchesFilter = switch (selectedPaymentFilter.value) {
        AdminStrings.paymentFilterStripe => item.isStripe,
        AdminStrings.paymentFilterCash => item.isCash,
        AdminStrings.paymentFilterPaid => item.isPaid,
        AdminStrings.paymentFilterUnpaid => !item.isPaid,
        _ => true,
      };
      final DateTime? localDate = Helpers.toPakistanTime(item.createdAt);
      final bool afterStart =
          paymentStartDate.value == null ||
          (localDate != null &&
              !localDate.isBefore(_dayStart(paymentStartDate.value!)));
      final bool beforeEnd =
          paymentEndDate.value == null ||
          (localDate != null &&
              !localDate.isAfter(_dayEnd(paymentEndDate.value!)));
      return matchesFilter && afterStart && beforeEnd;
    }).toList()..sort((AdminPaymentModel left, AdminPaymentModel right) {
      return (right.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(left.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0));
    });
  }

  /// Returns the latest bookings shown on the dashboard.
  List<AdminBookingModel> get recentBookings {
    final List<AdminBookingModel> recent = bookings.toList(growable: false)
      ..sort((AdminBookingModel left, AdminBookingModel right) {
        return (right.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              left.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
      });
    return recent.take(5).toList(growable: false);
  }

  /// Returns the revenue total for the active payments filter.
  double get filteredPaymentsTotal {
    return filteredPayments.fold<double>(0, (
      double total,
      AdminPaymentModel item,
    ) {
      return _isSuccessfulPaymentStatus(item.status)
          ? total + item.amount
          : total;
    });
  }

  /// Returns the number of transactions in the active payments filter.
  int get filteredTransactionsCount => filteredPayments.length;

  /// Returns the paid Stripe revenue for the active payments filter.
  double get stripePaymentsTotal {
    return filteredPayments.where((AdminPaymentModel item) {
      return item.isStripe && item.isPaid;
    }).fold<double>(0, (double total, AdminPaymentModel item) {
      return total + item.amount;
    });
  }

  /// Returns the paid cash revenue for the active payments filter.
  double get cashPaymentsTotal {
    return filteredPayments.where((AdminPaymentModel item) {
      return item.isCash && item.isPaid;
    }).fold<double>(0, (double total, AdminPaymentModel item) {
      return total + item.amount;
    });
  }

  /// Returns the bookings associated with a specific user.
  List<AdminBookingModel> bookingsForUser(String userId) {
    return bookings
        .where((AdminBookingModel item) => item.userId == userId)
        .toList()
      ..sort((AdminBookingModel left, AdminBookingModel right) {
        return (right.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              left.scheduledAt ?? DateTime.fromMillisecondsSinceEpoch(0),
            );
      });
  }

  /// Updates the booking search query.
  void setBookingSearchQuery(String value) => bookingSearchQuery.value = value;

  /// Updates the selected booking status filter.
  void setBookingStatus(String value) => selectedBookingStatus.value = value;

  /// Updates the selected payment filter.
  void setPaymentFilter(String value) => selectedPaymentFilter.value = value;

  /// Updates the booking sort option.
  void setBookingSort(String value) => selectedBookingSort.value = value;

  /// Clears the active booking date filter.
  void clearBookingDate() => selectedBookingDate.value = null;

  /// Clears the active payments date range.
  void clearPaymentRange() {
    paymentStartDate.value = null;
    paymentEndDate.value = null;
  }

  /// Formats a UTC timestamp for display in Pakistan time.
  String formatDateTime(
    DateTime? date, {
    String pattern = 'MMM d, yyyy h:mm a',
  }) {
    return Helpers.formatPakistanDateTime(date, pattern: pattern);
  }

  /// Formats a UTC date using the supplied display pattern.
  String formatDate(DateTime? date, {String pattern = 'MMM d, yyyy'}) {
    final DateTime? localDate = Helpers.toPakistanTime(date);
    if (localDate == null) {
      return '';
    }
    return DateFormat(pattern).format(localDate);
  }

  DateTime _dayEnd(DateTime value) {
    return DateTime(value.year, value.month, value.day, 23, 59, 59);
  }

  DateTime _dayStart(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  bool _isSuccessfulPaymentStatus(String status) {
    return const <String>{
      'paid',
      'completed',
      'success',
      'successful',
    }.contains(_normalizedStatus(status));
  }

  String _normalizedStatus(String status) {
    return status.trim().toLowerCase();
  }
}
