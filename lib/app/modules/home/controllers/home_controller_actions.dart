part of 'home_controller.dart';

extension HomeControllerActions on HomeController {
  /// Opens the explore screen from the home section header.
  void openExplore() => Get.toNamed(AppRoutes.explore);

  /// Opens the booking flow with the selected station pre-filled.
  void openStationBooking(ServiceStationModel station) {
    Get.toNamed(
      AppRoutes.selectService,
      arguments: ServiceStationBookingArguments.fromStation(station),
    );
  }
}
