import 'package:carwash/app/core/constants/app_strings.dart';
import 'package:carwash/app/data/models/booking_model.dart';
import 'package:carwash/app/data/models/location_model.dart';
import 'package:carwash/app/data/models/payment_method_model.dart';
import 'package:carwash/app/data/models/time_slot_model.dart';

class BookingFlowSeedData {
  /// Returns fallback location options for local development.
  static List<LocationModel> locations() {
    return const <LocationModel>[
      LocationModel(
        id: 'come-to-me',
        title: AppStrings.comeToMe,
        subtitle: 'Arrives in ~25 min',
        isSelected: false,
        kind: 'delivery',
      ),
      LocationModel(
        id: 'bring-it',
        title: AppStrings.iWillBringIt,
        subtitle: 'Drop at washer station',
        isSelected: false,
        kind: 'garage',
      ),
    ];
  }

  /// Returns fallback schedule slots for local development.
  static List<TimeSlotModel> timeSlots() {
    return const <TimeSlotModel>[
      TimeSlotModel(
        id: '08:00',
        label: '8:00 AM',
        isAvailable: true,
        isSelected: false,
      ),
      TimeSlotModel(
        id: '09:40',
        label: '9:40 AM',
        isAvailable: true,
        isSelected: true,
      ),
      TimeSlotModel(
        id: '14:00',
        label: '2:00 PM',
        isAvailable: true,
        isSelected: false,
      ),
      TimeSlotModel(
        id: '17:00',
        label: '5:00 PM',
        isAvailable: true,
        isSelected: false,
      ),
    ];
  }

  /// Returns fallback payment methods for local development.
  static List<PaymentMethodModel> paymentMethods() {
    return const <PaymentMethodModel>[
      PaymentMethodModel(
        id: 'stripe',
        title: AppStrings.stripe,
        subtitle: AppStrings.stripeCard,
        iconKey: 'card',
        isSelected: true,
      ),
      PaymentMethodModel(
        id: 'easypaisa',
        title: 'EasyPaisa',
        subtitle: 'Wallet',
        iconKey: 'wallet',
        isSelected: false,
      ),
      PaymentMethodModel(
        id: 'jazzcash',
        title: 'JazzCash',
        subtitle: 'Wallet',
        iconKey: 'walletAlt',
        isSelected: false,
      ),
      PaymentMethodModel(
        id: 'cash',
        title: 'Cash',
        subtitle: 'Pay on arrival',
        iconKey: 'cash',
        isSelected: false,
      ),
    ];
  }

  /// Returns fallback bookings for local development.
  static List<BookingModel> bookings() {
    return const <BookingModel>[
      BookingModel(
        id: 'booking-upcoming',
        status: AppStrings.upcoming,
        schedule: 'Today, 9:40 AM',
        address: 'Current doorstep location',
        amount: 2499,
        vehicle: 'Premium SUV',
        vehiclePlate: 'LEA-909',
        badges: <String>['Track', 'Scheduled'],
      ),
    ];
  }
}
