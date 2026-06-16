import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:carwash/app/data/models/package_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/reward_summary_model.dart';
import 'package:carwash/app/data/models/service_model.dart';
import 'package:carwash/app/data/models/time_slot_model.dart';
import 'package:carwash/app/data/models/washer_model.dart';
import 'package:carwash/app/data/providers/booking_provider.dart';

abstract class IBookingRepository {
  /// Fetches the home screen quick services.
  Future<List<ServiceModel>> getQuickServices();

  /// Fetches washer cards for the home screen.
  Future<List<WasherModel>> getWashers();

  /// Fetches nearby washer cards for the provided location.
  Future<List<WasherModel>> getNearbyWashers({
    required double latitude,
    required double longitude,
  });

  /// Fetches bookable packages.
  Future<List<PackageModel>> getPackages();

  /// Fetches saved locations.
  Future<List<LocationModel>> getLocations();

  /// Fetches bookable time slots.
  Future<List<TimeSlotModel>> getTimeSlots();

  /// Fetches available payment methods.
  Future<List<PaymentMethodModel>> getPaymentMethods();

  /// Fetches the user booking history.
  Future<List<BookingModel>> getBookings();

  /// Fetches the customer rewards summary.
  Future<RewardSummaryModel> getRewardSummary();

  /// Creates a new appointment booking.
  Future<BookingModel> createBooking(BookingModel booking);

  /// Updates a booking payment status and returns the refreshed booking.
  Future<BookingModel> updateBookingPaymentStatus({
    required String bookingId,
    required String paymentStatus,
  });

  /// Updates a booking Stripe payment intent ID and returns the refreshed booking.
  Future<BookingModel> updateBookingStripeIntentId({
    required String bookingId,
    required String stripePaymentIntentId,
  });

  /// Deletes an unpaid booking draft.
  Future<void> deleteBooking(String bookingId);

  /// Stores the selected customer location for the active user.
  Future<void> saveCustomerLocation(LocationModel location);
}

class BookingRepository implements IBookingRepository {
  BookingRepository(this._provider);

  final BookingProvider _provider;

  @override
  /// Fetches the home screen quick services.
  Future<List<ServiceModel>> getQuickServices() {
    return _provider.fetchQuickServices();
  }

  @override
  /// Fetches washer cards for the home screen.
  Future<List<WasherModel>> getWashers() {
    return _provider.fetchWashers();
  }

  @override
  /// Fetches nearby washer cards for the provided location.
  Future<List<WasherModel>> getNearbyWashers({
    required double latitude,
    required double longitude,
  }) {
    return _provider.fetchNearbyWashers(
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  /// Fetches bookable packages.
  Future<List<PackageModel>> getPackages() {
    return _provider.fetchPackages();
  }

  @override
  /// Fetches saved locations.
  Future<List<LocationModel>> getLocations() {
    return _provider.fetchLocations();
  }

  @override
  /// Fetches bookable time slots.
  Future<List<TimeSlotModel>> getTimeSlots() {
    return _provider.fetchTimeSlots();
  }

  @override
  /// Fetches available payment methods.
  Future<List<PaymentMethodModel>> getPaymentMethods() {
    return _provider.fetchPaymentMethods();
  }

  @override
  /// Fetches the user booking history.
  Future<List<BookingModel>> getBookings() {
    return _provider.fetchBookings();
  }

  @override
  /// Fetches the customer rewards summary.
  Future<RewardSummaryModel> getRewardSummary() {
    return _provider.fetchRewardSummary();
  }

  @override
  /// Creates a new appointment booking.
  Future<BookingModel> createBooking(BookingModel booking) {
    return _provider.createBooking(booking);
  }

  @override
  /// Updates a booking payment status and returns the refreshed booking.
  Future<BookingModel> updateBookingPaymentStatus({
    required String bookingId,
    required String paymentStatus,
  }) {
    return _provider.updateBookingPaymentStatus(
      bookingId: bookingId,
      paymentStatus: paymentStatus,
    );
  }

  @override
  /// Updates a booking Stripe payment intent ID and returns the refreshed booking.
  Future<BookingModel> updateBookingStripeIntentId({
    required String bookingId,
    required String stripePaymentIntentId,
  }) {
    return _provider.updateBookingStripeIntentId(
      bookingId: bookingId,
      stripePaymentIntentId: stripePaymentIntentId,
    );
  }

  @override
  /// Deletes an unpaid booking draft.
  Future<void> deleteBooking(String bookingId) {
    return _provider.deleteBooking(bookingId);
  }

  @override
  /// Stores the selected customer location for the active user.
  Future<void> saveCustomerLocation(LocationModel location) {
    return _provider.saveCustomerLocation(location);
  }
}
