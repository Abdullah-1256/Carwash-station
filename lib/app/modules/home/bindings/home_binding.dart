import 'package:carwash/app/data/providers/booking_provider.dart';
import 'package:carwash/app/data/repositories/booking_repository.dart';
import 'package:carwash/app/modules/home/controllers/explore_controller.dart';
import 'package:carwash/app/modules/home/controllers/home_controller.dart';
import 'package:get/get.dart';

class HomeBinding extends Bindings {
  @override
  /// Registers the home screen data layer and controller.
  void dependencies() {
    if (!Get.isRegistered<BookingProvider>()) {
      Get.lazyPut<BookingProvider>(() => BookingProvider(), fenix: true);
    }
    if (!Get.isRegistered<IBookingRepository>()) {
      Get.lazyPut<IBookingRepository>(
        () => BookingRepository(Get.find<BookingProvider>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<HomeController>()) {
      Get.put<HomeController>(
        HomeController(Get.find<IBookingRepository>()),
        permanent: true,
      );
    }
    if (!Get.isRegistered<ExploreController>()) {
      Get.lazyPut<ExploreController>(() => ExploreController(), fenix: true);
    }
  }
}
